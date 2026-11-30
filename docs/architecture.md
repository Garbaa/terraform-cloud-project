# Architecture

## Vue d'ensemble

| Couche | Composant | Emplacement |
|--------|-----------|-------------|
| Accès | Application Load Balancer (HTTP 80) | Sous-réseaux publics A et B |
| Application | 2 à 4 instances EC2 (Amazon Linux 2023, nginx) dans un Auto Scaling Group | Sous-réseaux privés App A et B |
| Données | RDS MySQL 8.0 chiffrée | Sous-réseaux privés DB A et B |
| Stockage | Bucket S3 (ressources, journaux, sauvegardes) | Service régional |
| Sortie | NAT Gateway (mises à jour des instances) | Sous-réseau public A |
| État Terraform | Bucket S3 versionné et chiffré, verrou `use_lockfile` | Bootstrap |

## Plan d'adressage (dev)

| Sous-réseau | CIDR | Zone | Accès Internet |
|-------------|------|------|----------------|
| Public A | 10.20.1.0/24 | us-east-1a | Oui (IGW) |
| Public B | 10.20.2.0/24 | us-east-1b | Oui (IGW) |
| App A | 10.20.11.0/24 | us-east-1a | Sortant seulement (NAT) |
| App B | 10.20.12.0/24 | us-east-1b | Sortant seulement (NAT) |
| DB A | 10.20.21.0/24 | us-east-1a | Aucun |
| DB B | 10.20.22.0/24 | us-east-1b | Aucun |

test utilise 10.21.0.0/16 et prod 10.22.0.0/16 : les environnements ne se chevauchent pas.

## Flux

1. L'utilisateur appelle l'URL de l'ALB en HTTP.
2. L'ALB transfère la requête à une instance saine du Target Group (health check `GET /` toutes les 15 s).
3. Les instances peuvent joindre la base sur le port 3306.
4. Les instances sortent vers Internet uniquement via la NAT Gateway (installation de nginx).

## Haute disponibilité

- Deux zones de disponibilité pour l'ALB, les instances et le subnet group RDS.
- L'Auto Scaling Group remplace automatiquement une instance défaillante (`health_check_type = "ELB"`).
- Politique de scaling : cible de 50 % de CPU moyen.
- En prod, RDS est déployée en Multi-AZ.
- Choix assumé en dev : une seule NAT Gateway (économie). En prod réelle, une NAT par zone supprimerait ce point de défaillance unique.

## Dépendances entre modules

```
network ──► security ──► load-balancer ──► compute
   │            │
   └────────────┴──────► database
storage (indépendant)
```

Les dépendances passent uniquement par les sorties des modules (`module.network.vpc_id`, etc.) : aucune dépendance implicite.

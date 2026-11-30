# Module security

Crée les trois Security Groups de la plateforme et fournit le profil IAM des instances.

| Security Group | Entrée autorisée | Sortie |
|----------------|------------------|--------|
| `<prefix>-alb-sg` | HTTP 80 depuis Internet | Port applicatif vers le SG app uniquement |
| `<prefix>-app-sg` | Port applicatif depuis le SG de l'ALB uniquement | Tout (mises à jour via la NAT Gateway) |
| `<prefix>-db-sg` | Port DB (3306) depuis le SG app uniquement | Aucune |

Aucun accès SSH n'est ouvert : l'administration se fait via AWS Systems Manager (Session Manager), ce qui évite d'exposer un port d'administration.

## IAM et AWS Academy

Le Learner Lab interdit la création de rôles IAM. Le module utilise donc le profil existant `LabInstanceProfile` (variable `instance_profile_name`). Sur un compte AWS standard, on créerait ici un rôle limité à SSM et CloudWatch, conformément au moindre privilège.

## HTTPS

HTTPS nécessite un certificat ACM et un nom de domaine, indisponibles dans le Learner Lab. Seul HTTP est ouvert ; c'est une limite documentée.

## Entrées

| Nom | Type | Défaut | Description |
|-----|------|--------|-------------|
| name_prefix | string | | Préfixe `<projet>-<env>` |
| vpc_id | string | | VPC cible |
| app_port | number | 80 | Port Web des instances |
| db_port | number | 3306 | Port de la base |
| instance_profile_name | string | LabInstanceProfile | Profil IAM des instances |
| tags | map(string) | {} | Tags supplémentaires |

## Sorties

`alb_sg_id`, `app_sg_id`, `db_sg_id`, `instance_profile_name`

## Exemple

```hcl
module "security" {
  source      = "../../modules/security"
  name_prefix = "cloud5-dev"
  vpc_id      = module.network.vpc_id
}
```

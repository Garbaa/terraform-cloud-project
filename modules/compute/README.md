# Module compute

Crée un Launch Template (Amazon Linux 2023, nginx via `user_data.sh`), un Auto Scaling Group réparti sur les sous-réseaux privés des deux zones et attaché au Target Group de l'ALB, et une politique de scaling sur le CPU.

## Sécurité

- Instances dans les sous-réseaux privés, sans IP publique.
- Security Group applicatif : trafic Web uniquement depuis l'ALB.
- IMDSv2 obligatoire, disque EBS chiffré.
- Profil IAM `LabInstanceProfile` (imposé par AWS Academy, qui interdit la création de rôles).

## Application de démonstration

La page affiche le nom d'hôte, l'ID d'instance et la zone. Actualiser l'URL de l'ALB montre la répartition entre les instances.

## Entrées

| Nom | Type | Défaut | Description |
|-----|------|--------|-------------|
| name_prefix | string | | Préfixe `<projet>-<env>` |
| app_subnet_ids | list(string) | | Sous-réseaux privés (au moins 2) |
| app_sg_id | string | | Security Group des instances |
| target_group_arn | string | | Target Group de l'ALB |
| instance_profile_name | string | | Profil IAM |
| instance_type | string | t3.micro | Type d'instance |
| min_size | number | 2 | Minimum d'instances |
| max_size | number | 4 | Maximum d'instances |
| desired_capacity | number | 2 | Capacité souhaitée |
| cpu_target | number | 50 | Cible CPU (%) |
| tags | map(string) | {} | Tags propagés aux instances |

## Sorties

`asg_name`, `launch_template_id`

## Coût

Chaque instance t3.micro est facturée à l'heure : détruire l'environnement après la démonstration.

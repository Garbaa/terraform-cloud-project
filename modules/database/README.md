# Module database

Crée une base RDS MySQL 8.0 privée : DB subnet group sur les sous-réseaux privés DB, groupe de paramètres (TLS obligatoire) et instance chiffrée.

## Sécurité

- `publicly_accessible = false` : aucune adresse publique.
- Sous-réseaux DB sans route vers Internet (module `network`).
- Security Group DB : port 3306 accepté uniquement depuis le SG applicatif (module `security`).
- Stockage chiffré (`storage_encrypted = true`).
- `require_secure_transport = 1` : connexions TLS obligatoires.
- Mot de passe généré par `random_password` : il n'apparaît ni dans Git ni dans `terraform.tfvars`. Il est conservé dans le state, stocké chiffré dans le backend S3 à accès restreint. Pour le lire : `terraform output -raw db_password`.

## Choix pour dev

`multi_az = false` et sauvegardes 1 jour pour limiter le coût. En prod, passer `multi_az = true` et augmenter `backup_retention_days`.

## Entrées

| Nom | Type | Défaut | Description |
|-----|------|--------|-------------|
| name_prefix | string | | Préfixe `<projet>-<env>` |
| db_subnet_ids | list(string) | | Sous-réseaux privés DB (au moins 2) |
| db_sg_id | string | | Security Group de la base |
| db_instance_class | string | db.t3.micro | Classe RDS |
| db_name | string | appdb | Nom de la base |
| db_username | string | dbadmin | Utilisateur administrateur |
| allocated_storage | number | 20 | Stockage (Go) |
| multi_az | bool | false | Multi-AZ |
| backup_retention_days | number | 1 | Rétention des sauvegardes |
| tags | map(string) | {} | Tags supplémentaires |

## Sorties

`db_endpoint`, `db_port`, `db_name`, `db_password` (sensible)

## Coût

L'instance RDS est facturée à l'heure : détruire l'environnement après la démonstration.

# Module storage

Crée un bucket S3 pour les ressources, journaux ou sauvegardes de l'application, avec versioning, chiffrement, blocage de l'accès public, règles de cycle de vie et HTTPS obligatoire.

## Pourquoi l'AWS CLI pour créer le bucket ?

Le Learner Lab AWS Academy refuse l'action `s3:GetBucketObjectLockConfiguration`. La ressource `aws_s3_bucket` l'appelle à chaque lecture : la création échoue alors, même si le bucket est bien créé (même constat que pour le bucket du backend, dossier `bootstrap`).

Solution retenue, toujours pilotée par Terraform :

1. `terraform_data` crée le bucket avec `aws s3api create-bucket` à l'`apply` et le supprime avec `aws s3 rb --force` au `destroy`.
2. Un bloc `data "aws_s3_bucket"` lit le bucket sans déclencher la lecture interdite.
3. Tous les réglages sont des ressources Terraform classiques.

Sur un compte AWS standard, on remplacerait simplement l'étape 1 par `resource "aws_s3_bucket"`.

Prérequis : AWS CLI v2 installée et configurée avec les mêmes identifiants que Terraform.

## Réglages

| Réglage | Valeur |
|---------|--------|
| Versioning | Activé |
| Chiffrement | SSE-S3 (AES256) |
| Accès public | Entièrement bloqué |
| Cycle de vie | Anciennes versions supprimées après 30 j, uploads incomplets après 7 j, `logs/` en STANDARD_IA après 30 j |
| Bucket policy | Refus de toute requête non HTTPS |

## Entrées

| Nom | Type | Défaut | Description |
|-----|------|--------|-------------|
| name_prefix | string | | Préfixe `<projet>-<env>` (minuscules) |
| aws_region | string | | Région du bucket |
| noncurrent_expiration_days | number | 30 | Expiration des anciennes versions |
| logs_transition_days | number | 30 | Passage de `logs/` en STANDARD_IA |
| tags | map(string) | {} | Tags du bucket, appliqués par `aws s3api put-bucket-tagging` (valeurs sans espace) |

## Sorties

`bucket_name`, `bucket_arn`

## Limite connue

`aws s3 rb --force` supprime les objets courants, pas les anciennes versions. Si des objets ont été modifiés, vider les versions dans la console avant `terraform destroy`.

# Choix de sécurité

## Réseau

| Mesure | Mise en œuvre |
|--------|---------------|
| Instances non exposées | Sous-réseaux privés, sans IP publique |
| Base isolée | Sous-réseaux DB sans aucune route vers Internet, `publicly_accessible = false` |
| Sortie contrôlée | NAT Gateway pour les mises à jour, pas d'entrée possible |

## Security Groups (chaînés)

| SG | Entrée | Source |
|----|--------|--------|
| `alb-sg` | TCP 80 | 0.0.0.0/0 |
| `app-sg` | TCP 80 | **SG de l'ALB uniquement** |
| `db-sg` | TCP 3306 | **SG applicatif uniquement** |

La sortie de l'ALB est limitée au port applicatif vers le SG app.

## Accès administratif

Aucun port SSH ouvert, aucune paire de clés. L'administration passe par AWS Systems Manager Session Manager, autorisé par le profil d'instance : accès tracé, sans port exposé.

## IAM et moindre privilège

Le Learner Lab interdit la création de rôles : les instances utilisent `LabInstanceProfile`. Sur un compte standard, le module `security` créerait un rôle limité à `AmazonSSMManagedInstanceCore` et à l'écriture CloudWatch Logs.

Pour le pipeline, l'idéal est une fédération OIDC GitHub → rôle IAM limité. Indisponible dans le Learner Lab, elle est remplacée par des identifiants temporaires stockés dans les secrets GitHub.

## Secrets

| Secret | Traitement |
|--------|------------|
| Identifiants AWS | Fichier local `~/.aws/credentials` ou secrets GitHub ; jamais dans Git |
| Mot de passe RDS | `random_password`, output marqué `sensitive` |
| `terraform.tfvars` | Exclu par `.gitignore` ; seul `terraform.tfvars.example` est versionné |
| State Terraform | Exclu de Git, stocké dans S3 chiffré |

## Chiffrement

| Donnée | Chiffrement |
|--------|-------------|
| State Terraform | SSE-S3 + `encrypt = true` dans le backend |
| Bucket de stockage | SSE-S3 |
| Disques EC2 | EBS chiffré |
| Base RDS | `storage_encrypted = true` |
| Transport vers RDS | `require_secure_transport = 1` (TLS obligatoire) |
| Transport vers S3 | Bucket policy refusant toute requête non HTTPS |

## Durcissement des instances

- IMDSv2 obligatoire (`http_tokens = "required"`).
- Image Amazon Linux 2023 à jour au lancement.

## Buckets S3

Accès public entièrement bloqué, versioning activé, HTTPS obligatoire, cycle de vie (anciennes versions supprimées après 30 jours).

## Limite connue

L'ALB n'écoute qu'en HTTP : le Learner Lab ne fournit ni certificat ACM ni domaine. En production, on ajouterait un listener HTTPS 443 avec certificat ACM et une redirection 80 → 443.

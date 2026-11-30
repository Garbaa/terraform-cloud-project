# Projet Terraform : infrastructure Cloud avec CI/CD

Déploiement automatisé, sur AWS, d'une application Web hautement disponible : VPC sur deux zones, Application Load Balancer, Auto Scaling Group d'instances privées, base RDS MySQL privée et bucket S3. Le code est découpé en modules Terraform réutilisables, déployable dans trois environnements (dev, test, prod), avec un état distant chiffré et un pipeline GitHub Actions.

Projet réalisé sur **AWS Academy Learner Lab** (région `us-east-1`).

## Architecture

```mermaid
flowchart TB
    U[Internet] --> ALB
    subgraph VPC["VPC 10.20.0.0/16"]
      subgraph A["us-east-1a"]
        PA[Public A 10.20.1.0/24] --- NAT[NAT Gateway]
        AA[App A 10.20.11.0/24] --- EC2A[EC2 nginx]
        DA[DB A 10.20.21.0/24] --- RDS[(RDS MySQL)]
      end
      subgraph B["us-east-1b"]
        PB[Public B 10.20.2.0/24]
        AB[App B 10.20.12.0/24] --- EC2B[EC2 nginx]
        DB2[DB B 10.20.22.0/24]
      end
      ALB[Application Load Balancer] --> EC2A
      ALB --> EC2B
      EC2A --> RDS
      EC2B --> RDS
    end
    IGW[Internet Gateway] --- PA
    IGW --- PB
    EC2A -. sortie .-> NAT
    EC2B -. sortie .-> NAT
    S3[(Bucket S3)]
```

Détails : [docs/architecture.md](docs/architecture.md).

## Arborescence

```
terraform-cloud-project/
├── .github/workflows/terraform.yml   Pipeline CI/CD
├── bootstrap/                        Bucket S3 du state (à appliquer une seule fois)
├── modules/
│   ├── network/                      VPC, sous-réseaux, IGW, NAT, routage
│   ├── security/                     Security Groups, profil IAM
│   ├── load-balancer/                ALB, Target Group, listener, health check
│   ├── compute/                      Launch Template, Auto Scaling Group, scaling
│   ├── database/                     RDS MySQL, subnet group, paramètres
│   └── storage/                      S3 : versioning, chiffrement, cycle de vie
├── environments/
│   ├── dev/                          Dimensionnement minimal
│   ├── test/                         Proche de prod mais réduit
│   └── prod/                         t3.small, RDS Multi-AZ
└── docs/                             Architecture, sécurité, coûts, tests
```

## Prérequis

| Outil | Version |
|-------|---------|
| Terraform | >= 1.6.0 (testé avec 1.16.5) |
| Provider AWS | ~> 5.0 |
| AWS CLI | v2 (utilisée par le module storage) |
| Git | toute version récente |
| Compte AWS | AWS Academy Learner Lab ou compte standard |

## Authentification (sans secret en clair)

Aucune clé n'est écrite dans le dépôt.

- **En local** : copier les identifiants temporaires du Learner Lab (*AWS Details* → *AWS CLI*) dans `~/.aws/credentials`. Ils expirent à la fin de la session.
- **Dans le pipeline** : les identifiants sont stockés dans les secrets GitHub `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY` et `AWS_SESSION_TOKEN`, jamais affichés dans les journaux.
- **Mot de passe de la base** : généré par Terraform (`random_password`), conservé uniquement dans le state chiffré.

## Utilisation

### 1. Bootstrap (une seule fois)

```bash
cd bootstrap
cp terraform.tfvars.example terraform.tfvars   # renseigner les valeurs
terraform init
terraform apply
```

### 2. Déployer un environnement

```bash
cd environments/dev
cp terraform.tfvars.example terraform.tfvars   # renseigner owner
terraform init
terraform fmt -check -recursive ../..
terraform validate
terraform plan
terraform apply
```

L'URL de l'application s'affiche dans l'output `alb_url` (HTTP).

### 3. Détruire

```bash
terraform destroy
```

## Modules

| Module | Rôle | Sorties principales |
|--------|------|---------------------|
| [network](modules/network/README.md) | VPC 2 AZ, 6 sous-réseaux, IGW, NAT, routage | `vpc_id`, `public_subnet_ids`, `app_subnet_ids`, `db_subnet_ids` |
| [security](modules/security/README.md) | SG ALB → App → DB, profil IAM | `alb_sg_id`, `app_sg_id`, `db_sg_id` |
| [load-balancer](modules/load-balancer/README.md) | ALB, Target Group, health check | `alb_dns_name`, `target_group_arn` |
| [compute](modules/compute/README.md) | Launch Template, ASG, scaling CPU | `asg_name` |
| [database](modules/database/README.md) | RDS MySQL privée et chiffrée | `db_endpoint` |
| [storage](modules/storage/README.md) | Bucket S3 sécurisé | `bucket_name` |

## Variables principales

| Variable | dev | test | prod |
|----------|-----|------|------|
| `aws_region` | us-east-1 | us-east-1 | us-east-1 |
| `vpc_cidr` | 10.20.0.0/16 | 10.21.0.0/16 | 10.22.0.0/16 |
| `instance_type` | t3.micro | t3.micro | t3.small |
| `min_size` / `max_size` | 2 / 4 | 2 / 3 | 2 / 4 |
| `db_instance_class` | db.t3.micro | db.t3.micro | db.t3.small |
| `db_multi_az` | false | false | true |
| `project_name` | cloud5 | cloud5 | cloud5 |

Chaque environnement a son propre state : `s3://<bucket>/<env>/terraform.tfstate`.

## Pipeline CI/CD

Fichier : [.github/workflows/terraform.yml](.github/workflows/terraform.yml).

| Déclencheur | Étapes |
|-------------|--------|
| Pull Request vers `main` | checkout → Terraform → `fmt -check` → `init` + `validate` (dev, test, prod) → authentification AWS → `plan` dev → plan publié en artefact et en résumé |
| Push sur `main` | idem |
| Lancement manuel (`workflow_dispatch`) | choix de l'environnement et de l'action ; `apply` seulement depuis `main`, à partir du plan validé |

Aucun `apply` n'est automatique : la mise en production est toujours une action manuelle, déclenchée depuis la branche protégée `main`.

## Coûts et limites

Estimation : environ **0,12 $/h** pour dev (≈ 92 $/mois s'il tournait en continu). Détails : [docs/couts.md](docs/couts.md). L'environnement est détruit après chaque démonstration.

Limites connues (Learner Lab) :

- Pas de création de rôle IAM : utilisation de `LabInstanceProfile`.
- Lecture `s3:GetBucketObjectLockConfiguration` interdite : buckets créés hors de la ressource `aws_s3_bucket`.
- Pas de certificat ACM ni de domaine : ALB en HTTP uniquement. Les navigateurs qui forcent HTTPS (ex. Brave) doivent être configurés en conséquence.
- Identifiants temporaires : à renouveler dans les secrets GitHub à chaque session.

## Dépannage

| Problème | Solution |
|----------|----------|
| `ExpiredToken` | Recopier les identifiants du Learner Lab |
| `Error acquiring the state lock` après une coupure | Vérifier qu'aucun Terraform ne tourne, puis `terraform force-unlock <ID>` |
| Ressource créée mais absente du state (apply interrompu) | `terraform import <adresse> <id>` |
| `ERR_TIMED_OUT` sur l'URL de l'ALB | Le navigateur force HTTPS : utiliser `http://` dans Edge ou Chrome |
| 502/503 juste après l'apply | Attendre 3 à 4 min que les instances deviennent *Healthy* |
| `AccessDenied` sur `GetBucketObjectLockConfiguration` | Restriction du Learner Lab, voir module storage |

## Documentation

- [Architecture](docs/architecture.md)
- [Choix de sécurité](docs/securite.md)
- [Estimation des coûts](docs/couts.md)
- [Résultats des tests](docs/tests.md)

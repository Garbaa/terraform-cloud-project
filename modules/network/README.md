# Module network

Crée le réseau de la plateforme : VPC sur deux zones, 2 sous-réseaux publics, 2 privés applicatifs, 2 privés base de données, Internet Gateway, une NAT Gateway (sortie contrôlée des instances privées) et les tables de routage. Les sous-réseaux DB n'ont aucune route vers Internet.

## Entrées

| Nom | Type | Description |
|-----|------|-------------|
| name_prefix | string | Préfixe `<projet>-<env>` |
| vpc_cidr | string | CIDR du VPC |
| azs | list(string) | Zones (au moins 2) |
| public_subnet_cidrs | list(string) | CIDR publics |
| app_subnet_cidrs | list(string) | CIDR privés applicatifs |
| db_subnet_cidrs | list(string) | CIDR privés DB |
| tags | map(string) | Tags supplémentaires |

## Sorties

`vpc_id`, `vpc_cidr`, `public_subnet_ids`, `app_subnet_ids`, `db_subnet_ids`

## Exemple

```hcl
module "network" {
  source              = "../../modules/network"
  name_prefix         = "cloud5-dev"
  vpc_cidr            = "10.20.0.0/16"
  azs                 = ["us-east-1a", "us-east-1b"]
  public_subnet_cidrs = ["10.20.1.0/24", "10.20.2.0/24"]
  app_subnet_cidrs    = ["10.20.11.0/24", "10.20.12.0/24"]
  db_subnet_cidrs     = ["10.20.21.0/24", "10.20.22.0/24"]
}
```

## Coût

La NAT Gateway et son IP élastique sont facturées à l'heure : détruire l'environnement après la démonstration.

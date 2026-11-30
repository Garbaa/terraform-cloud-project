# Module load-balancer

Crée un Application Load Balancer public sur les deux sous-réseaux publics, un Target Group HTTP avec health check et un listener HTTP sur le port 80.

Les instances ne sont pas enregistrées ici : l'Auto Scaling Group du module `compute` les attache au Target Group via `target_group_arn`.

## Health check

`GET /` toutes les 15 s, réponse `200` attendue. Une instance devient *healthy* après 2 succès et *unhealthy* après 2 échecs, ce qui accélère le test de panne.

## HTTPS

Un listener HTTPS nécessite un certificat ACM et un nom de domaine, indisponibles dans le Learner Lab. Seul HTTP est configuré ; c'est une limite documentée.

## Entrées

| Nom | Type | Défaut | Description |
|-----|------|--------|-------------|
| name_prefix | string | | Préfixe `<projet>-<env>` (28 caractères max) |
| vpc_id | string | | VPC cible |
| public_subnet_ids | list(string) | | Sous-réseaux publics (au moins 2) |
| alb_sg_id | string | | Security Group de l'ALB |
| app_port | number | 80 | Port des instances |
| health_check_path | string | / | Chemin du health check |
| tags | map(string) | {} | Tags supplémentaires |

## Sorties

`alb_dns_name`, `alb_arn`, `target_group_arn`

## Exemple

```hcl
module "load_balancer" {
  source            = "../../modules/load-balancer"
  name_prefix       = "cloud5-dev"
  vpc_id            = module.network.vpc_id
  public_subnet_ids = module.network.public_subnet_ids
  alb_sg_id         = module.security.alb_sg_id
}
```

## Coût

L'ALB est facturé à l'heure : détruire l'environnement après la démonstration.

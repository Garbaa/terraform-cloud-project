# Estimation des coûts

Tarifs publics AWS indicatifs pour `us-east-1` (à la demande, hors offre gratuite). Ce sont des estimations : les montants réels dépendent du trafic et des tarifs en vigueur.

## Ressources payantes

| Ressource | Quantité dev | Prix unitaire | dev / heure | dev / mois (730 h) |
|-----------|--------------|---------------|-------------|--------------------|
| NAT Gateway | 1 | 0,045 $/h + 0,045 $/Go traité | 0,045 $ | ≈ 32,9 $ |
| Application Load Balancer | 1 | 0,0225 $/h + LCU | 0,023 $ | ≈ 16,4 $ |
| EC2 t3.micro | 2 | 0,0104 $/h | 0,021 $ | ≈ 15,2 $ |
| RDS db.t3.micro | 1 | 0,017 $/h | 0,017 $ | ≈ 12,4 $ |
| Stockage RDS gp3 | 20 Go | 0,115 $/Go-mois | — | ≈ 2,3 $ |
| EBS gp3 | 2 × 8 Go | 0,08 $/Go-mois | — | ≈ 1,3 $ |
| IPv4 publiques (NAT, ALB) | ≈ 3 | 0,005 $/h | 0,015 $ | ≈ 11 $ |
| S3 (state + stockage) | < 1 Go | 0,023 $/Go-mois | — | < 0,1 $ |
| **Total dev** | | | **≈ 0,12 $/h** | **≈ 92 $/mois** |

## Comparaison des environnements (par mois, fonctionnement continu)

| Environnement | Différences | Estimation |
|---------------|-------------|------------|
| dev | t3.micro, RDS mono-AZ | ≈ 92 $ |
| test | identique à dev, max 3 instances | ≈ 92 $ |
| prod | 2 × t3.small (0,0208 $/h), RDS db.t3.small Multi-AZ (≈ 0,068 $/h) | ≈ 150 $ |

## Ressources gratuites

VPC, sous-réseaux, tables de routage, Internet Gateway, Security Groups, Launch Template, Auto Scaling Group, Target Group, DB subnet group, groupe de paramètres.

## Maîtrise des coûts

- L'environnement est détruit (`terraform destroy`) après chaque démonstration : une démonstration d'une heure coûte environ 0,12 $.
- Dimensionnement minimal en dev (t3.micro, db.t3.micro, une seule NAT).
- Cycle de vie S3 : suppression des anciennes versions après 30 jours, passage des journaux en STANDARD_IA.
- Validation des variables : types d'instances limités à t2/t3 micro à medium.
- La NAT Gateway est le poste le plus coûteux : en dev, on pourrait la remplacer par des VPC endpoints ou une AMI préconstruite.

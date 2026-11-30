# Résultats des tests obligatoires

Environnement : dev, AWS Academy Learner Lab, us-east-1.

| Test | Procédure | Résultat attendu | Résultat obtenu |
|------|-----------|------------------|-----------------|
| Format | `terraform fmt -check -recursive` | Aucune différence | ✅ Aucune différence |
| Validation | `terraform validate` | Success | ✅ Success (dev, test, prod) |
| Plan | `terraform plan` | Plan sans erreur | ✅ dev appliqué ; test : `Plan: 45 to add` |
| Accès Web | Ouvrir l'URL de l'ALB | Page disponible | ✅ Page « Terraform Cloud Project », HTTP 200 |
| Répartition | Actualiser plusieurs fois | Plusieurs hôtes | ✅ `ip-10-20-11-143` (us-east-1a) et `ip-10-20-12-116` (us-east-1b) en alternance |
| Panne | Arrêter une instance | Service toujours disponible | ✅ Le site répond avec l'instance restante ; l'ASG lance une instance de remplacement |
| Auto Scaling | Modifier temporairement la capacité | Nombre d'instances adapté | ✅ Remplacement automatique après la panne, retour à 2/2 Healthy sur 2 zones |
| Sécurité DB | Tester depuis Internet | Accès refusé | ✅ `Publicly accessible : No`, sous-réseaux sans route Internet, SG DB limité au SG applicatif |
| Destruction | `terraform destroy` | Ressources supprimées | ✅ `Destroy complete` (dev détruit après chaque séance) |

## Contrôles complémentaires

| Contrôle | Résultat |
|----------|----------|
| Target Group | 2 cibles *Healthy*, une par zone |
| Backend distant | `Releasing state lock` visible : verrou actif |
| Bucket policy | Accès HTTP refusé, HTTPS accepté |
| Tags | Project, Environment, Owner, ManagedBy présents sur les ressources |
| Dépôt | Aucun `.terraform`, `tfstate` ni `tfvars` versionné |

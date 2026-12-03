# Rapports des tests dynamiques (étape 5 de la pipeline)

Rapports archivés depuis la pipeline #121 du 25.11.2026 (exécution 45633279542, `main`, déploiement prod approuvé), joués contre le portail dev via CloudFront.

| Fichier | Outil | Résultat | Seuil du cahier des charges |
|---|---|---|---|
| `zap-dev.html`, `zap-dev.md`, `zap-dev.json` | OWASP ZAP baseline (DAST) | 0 alerte, 66 contrôles passés, 2 ignorés et justifiés dans `tests/dast/zap-regles.tsv` | 0 alerte *high* |
| `k6-dev.txt`, `k6-dev.json` | k6, 20 utilisateurs virtuels, 3 min | p95 190 ms, p99 324 ms, 0 % d'erreur (0 sur 7 656 requêtes) | p95 < 500 ms, p99 < 1 s, erreurs < 0,5 % |
| `lighthouse-dev.report.html`, `.json` | Lighthouse 12.8.2, page d'accueil | performance 100, accessibilité 100, bonnes pratiques 96, SEO 100 | performance ≥ 85, accessibilité ≥ 90 |

Le jeton de test de charge (en-tête `x-test-charge`), enregistré par Lighthouse dans ses rapports, est remplacé par `<jeton-masque>`. Depuis, Lighthouse ne l'envoie plus : une seule page chargée reste loin de la limite du WAF.

Les mesures réseau, DNS, CloudFront, WAF et l'alarme de bout en bout sont dans `docs/captures` (sprints 9 à 12) et dans `docs/rapport-final.md`.

#!/usr/bin/env bash
# Étape 7 : vérifications après déploiement (alarmes, conformité, dérive des piles).
set -euo pipefail
ENV="${ENVIRONNEMENT:-prod}"

echo "## Vérifications post-déploiement ($ENV, $(date -u +%FT%TZ))"
echo
# piles du portail lues par leur nom (le rôle de la pipeline n'a pas de droit de lecture sur toutes les piles)
piles=""
for modele in $(ls templates/[01][0-9]-*.yaml | sort); do
  base=$(basename "$modele" .yaml)
  [[ "$base" == 00-* ]] && continue
  pile="portail-${ENV}-${base#*-}"
  aws cloudformation describe-stacks --stack-name "$pile" > /dev/null 2>&1 && piles="$piles $pile"
done
echo "### Piles CloudFormation"
for pile in $piles; do
  echo "- $pile : $(aws cloudformation describe-stacks --stack-name "$pile" --query 'Stacks[0].StackStatus' --output text)"
done

echo
echo "### Dérive des piles"
for pile in $piles; do
  id=$(aws cloudformation detect-stack-drift --stack-name "$pile" --query StackDriftDetectionId --output text)
  for _ in $(seq 1 30); do
    etat=$(aws cloudformation describe-stack-drift-detection-status --stack-drift-detection-id "$id" \
      --query '[DetectionStatus,StackDriftStatus]' --output text)
    [[ "$etat" == DETECTION_IN_PROGRESS* ]] || break
    sleep 5
  done
  echo "- $pile : $etat"
done

echo
echo "### Alarmes en état ALARM"
alarmes=$(aws cloudwatch describe-alarms --state-value ALARM --alarm-name-prefix "portail-${ENV}" \
  --query 'MetricAlarms[].AlarmName' --output text)
echo "- ${alarmes:-aucune}"

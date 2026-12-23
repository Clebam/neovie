# Contribuer

Merci de votre intérêt. Pour une idée ou un problème, ouvrez d'abord une issue.

## Règles

- **Jamais de donnée de santé réelle** : code, tests, captures, issues. Les exemples utilisent des données inventées.
- Néovie n'est pas un dispositif médical : pas de calcul de dose, pas de conseil de dose, pas d'interprétation des résultats, pas d'accès à internet.
- Code et commentaires en anglais, textes de l'interface en français dans `app/lib/l10n/app_fr.arb`.
- L'heure vient de `clockProvider`, jamais de `DateTime.now()`.
- Un changement de base de données demande une nouvelle version de schéma, son étape de migration et son test.

## Travailler sur le code

```bash
scripts/install-toolchain.sh   # Flutter, JDK et SDK Android dans .toolchain/ (Linux x86-64)
. ./env.sh
cd app
flutter pub get
../scripts/run-tests.sh        # tous les tests, avec une limite de mémoire
```

## Proposer un changement

1. Une branche courte par sujet, depuis `main`.
2. Un titre au format [Conventional Commits](https://www.conventionalcommits.org/fr/v1.0.0/) : `feat: …`, `fix: …`.
3. Une ligne dans `CHANGELOG.md`, sous `[Unreleased]`, si le changement se voit dans l'application.
4. Une pull request : les vérifications doivent passer. Elle est fusionnée en un seul commit (squash).

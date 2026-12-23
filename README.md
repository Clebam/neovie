<p align="center"><img src="docs/brand/logo.svg" alt="Néovie" width="120"></p>

# Néovie

Application Android de suivi personnel après une greffe : rappels de médicaments, stock, pharmacie, pilulier, bilans, mesures et rendez-vous.

**[Voir les écrans](https://clebam.github.io/neovie/)** · **[Télécharger une version de test](https://github.com/Clebam/neovie/releases)**

> Néovie n'est pas un dispositif médical. Elle ne calcule pas de dose, n'en conseille pas et n'interprète pas les résultats. Suivez toujours les consignes de votre équipe médicale.

## Principes

- **Tout reste sur le téléphone** : base chiffrée, aucun compte, aucun serveur, aucune permission `INTERNET`.
- **Rien n'est décidé à votre place** : l'application rappelle et note, elle ne conseille pas.
- **Lisible** : grand texte, contrastes et lecteur d'écran pris en compte.

## Construire l'application

Sous Linux x86-64, sans droit administrateur. Tout est installé dans `.toolchain/`.

```bash
scripts/install-toolchain.sh
. ./env.sh
cd app
flutter pub get
../scripts/run-tests.sh
flutter run
```

Un APK `release` demande votre propre clé de signature, décrite dans `app/android/key.properties` (`storeFile`, `storePassword`, `keyAlias`, `keyPassword`).

| Dossier | Contenu |
|---|---|
| `app/lib/domain/` | Règles métier, sans Flutter ni base de données |
| `app/lib/data/` | Base chiffrée (drift) et accès aux données |
| `app/lib/reminders/` | Notifications et alarmes |
| `app/lib/ui/` | Écrans |
| `app/lib/l10n/` | Textes de l'interface |
| `scripts/` | Outillage, tests, vérification de l'APK, mise à jour de la base des médicaments |
| `site/` | Site de présentation |

## Participer

Lisez [CONTRIBUTING.md](CONTRIBUTING.md). Pour une faille de sécurité : [SECURITY.md](SECURITY.md).

**N'écrivez jamais d'information de santé dans une issue** : tout le monde peut la lire.

## Sources et licences

- Noms des médicaments et codes des boîtes : [base de données publique des médicaments](https://base-donnees-publique.medicaments.gouv.fr/), Licence Ouverte. La date de mise à jour est dans `Réglages` > `À propos`. Cette mention ne vaut pas caution de l'ANSM, de la HAS ou de l'UNCAM.
- Lecture des codes et des ordonnances : Google ML Kit, sur l'appareil, sous ses propres conditions.
- Code : [Apache-2.0](LICENSE). Toute copie ou application dérivée doit garder la mention de Néovie et le lien du fichier [NOTICE](NOTICE). Merci de lui donner un autre nom, un autre logo et un autre `applicationId`.
- `app/assets/drugs.json` vient de la base publique ci-dessus : Licence Ouverte, pas Apache-2.0.

# Sécurité

## Signaler une faille

N'ouvrez pas d'issue publique. Utilisez l'onglet **Security** du repo, puis **Report a vulnerability** : le message reste privé.

N'y mettez aucune donnée de santé réelle.

## Versions suivies

Seule la dernière version publiée reçoit des corrections.

## Ce qui protège les données

- Aucune permission `INTERNET` : l'application ne peut rien envoyer. `scripts/check-apk.sh` refuse un APK qui la demande.
- Base de données chiffrée, clé gardée par Android Keystore.
- Sauvegardes chiffrées par un mot de passe choisi par l'utilisateur.
- Sauvegarde automatique d'Android désactivée.

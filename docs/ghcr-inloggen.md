# Inloggen bij GHCR voor private container images

Een deel van de container images van team BRP-API staat als private package in de GitHub Container Registry (GHCR) van de organisatie `brp-api`, bijvoorbeeld `ghcr.io/brp-api/brp-testdata-db` en `ghcr.io/brp-api/brp-keycloak`. Om zo'n image lokaal te pullen, log je eenmalig in met een personal access token.

Dit is de enige plek waar deze werkwijze staat. Andere repositories verwijzen hiernaar.

## Stappen

1. **Vraag leestoegang** tot de packages die je nodig hebt aan een beheerder van de organisatie `brp-api`. Zonder die toegang faalt de pull met `denied`, ook als het inloggen lukt.

2. **Maak een personal access token (classic)** via GitHub → Settings → Developer settings → [Personal access tokens → Tokens (classic)](https://github.com/settings/tokens/new?scopes=read:packages&description=ghcr-pull-brp-api). De link vult de scope en de naam al in.
   - Scope: alleen `read:packages`. Dat is genoeg om te pullen. Kies niet `write:packages`: daarbij vinkt GitHub ook `repo` aan, en dan kan het token veel meer.
   - GHCR ondersteunt geen fine-grained tokens.
   - Zet een vervaldatum, bijvoorbeeld 90 dagen.
   - Gebruik niet `gh auth token`. Dat token heeft veel meer rechten en Docker bewaart het permanent.

3. **Laat Docker Desktop inloggen bij GHCR.** Dat doe je in de terminal met `docker login`. De knop *Sign in* in de Docker Desktop-app is alleen voor Docker Hub en werkt niet voor GHCR. Zorg dat Docker Desktop draait en voer dan het volgende uit, zodat het token niet in je shellhistorie komt:

   macOS en Linux:

   ```sh
   read -rs GHCR_TOKEN   # plak het token en druk op Enter
   echo "$GHCR_TOKEN" | docker login ghcr.io -u <github-gebruikersnaam> --password-stdin
   unset GHCR_TOKEN
   ```

   Windows (PowerShell):

   ```powershell
   $token = Read-Host -AsSecureString   # plak het token en druk op Enter
   [System.Net.NetworkCredential]::new('', $token).Password | docker login ghcr.io -u <github-gebruikersnaam> --password-stdin
   Remove-Variable token
   ```

   Bij `Login Succeeded` bewaart Docker Desktop het token in de credential store van het besturingssysteem (macOS: Sleutelhanger, Windows: Credential Manager). Daarna gebruiken `docker pull`, `docker compose` en Testcontainers dat token automatisch. Je hoeft dus niet per tool apart in te loggen.

4. **Pull een image** om te controleren dat het werkt, bijvoorbeeld:

   ```sh
   docker pull ghcr.io/brp-api/brp-testdata-db:latest
   ```

## Als het niet werkt

| Melding | Oorzaak | Oplossing |
|---|---|---|
| `denied` | Je hebt geen leestoegang tot de package. | Vraag toegang aan (stap 1). |
| `unauthorized` | Het token is verlopen of ingetrokken, of je bent niet ingelogd. | Maak een nieuw token en herhaal stap 3. |

Uitloggen kan met `docker logout ghcr.io`.

## In GitHub Actions

In een workflow log je niet in met een personal access token, maar met het `GITHUB_TOKEN` van de run en `permissions: packages: read`. De repository moet daarvoor leestoegang tot de package hebben. Zie de documentatie bij het image dat je gebruikt.

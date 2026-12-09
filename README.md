# AXDemo – Huskeseddel til SIMATIC AX på S7-1200 G2

SIMATIC AX-projekt til **CPU 1214C DC/DC/DC (6ES7 214-1AH50-0XB0, FW V4.1)**.
Programmet tænder og slukker den indbyggede udgang **%Q0.0** (set/reset-lås, hvor reset vinder).

| Signal        | Adresse | Beskrivelse                                  |
|---------------|---------|----------------------------------------------|
| `btnSet`      | %I0.0   | Trykknap: tænd udgangen                      |
| `btnReset`    | %I0.1   | Trykknap: sluk udgangen (vinder over set)    |
| `lampOut`     | %Q0.0   | Udgangen, der tændes og slukkes              |
| `cmdSet`      | –       | Softwarekommando TÆND (nulstiller sig selv)  |
| `cmdReset`    | –       | Softwarekommando SLUK (nulstiller sig selv)  |
| `outputState` | –       | Udgangens aktuelle tilstand                  |

---

## 1. Hurtig start

### Forudsætninger
- AX Code (VS Code-baseret IDE) med SIMATIC AX-extensions
- Apax er installeret, og du er logget ind (`apax login`)
- Git Bash eller en anden bash-shell, da scripts bruger `chmod` og `.sh`
- `openssl` i PATH (bruges til at lave certifikatet)
- PC'en er på samme net som PLC'en, f.eks. 192.168.1.x/24

### Trin for trin (første gang)

| # | Hvad | Kommando / handling |
|---|------|---------------------|
| 1 | Hent alle pakker | `apax install` |
| 2 | Tjek variablerne i `apax.yml` | `IP_ADDRESS`, `MASTER_PW`, `USER_NAME`, `USER_PASSWORD`, `CERT_PASSPHRASE` |
| 3 | Læs cybersikkerheds-disclaimeren og accepter den | Sæt `ACCEPT_SECURITY_DISCLAIMER: "--accept-security-disclaimer"` |
| 4 | Tjek at IP-adressen er den samme alle 3 steder | `apax.yml`, `hwc/Device_PLC_1.hwl.yml`, `.vscode/launch.json` |
| 5 | Opsæt sikkerheden (certifikat, master-password, bruger) | `apax initial_plc_setup` |
| 6 | Kompilér hardwarekonfigurationen | `apax hw_compile` |
| 7 | Load hardwarekonfigurationen til PLC'en | `apax hw_load` |
| 8 | Byg og load programmet | `apax dlplc` |
| 9 | Sæt PLC'en i RUN (hvis den ikke allerede er det) | `apax plc_run` |
| 10 | Test online | `apax output_set` / `apax output_reset` / `apax monitor` |

> Trin 6–8 kan klares i ét hug med `apax compile_and_load_all`.

> **Ny PLC uden IP-adresse?** Brug DCP-værktøjet (`@ax-as/dcp-utility`) til at finde PLC'en
> på netværket og give den en IP-adresse/et navn, før du loader første gang.
> Kør `apax dcp-utility --help` for at se, hvilke kommandoer der findes.

---

## 2. Daglig brug

| Kommando                     | Hvad sker der                                         | Hvornår                                |
|------------------------------|-------------------------------------------------------|----------------------------------------|
| `apax make`                  | Kompilerer ST-koden                                   | Efter ændringer i `src/`               |
| `apax load`                  | Loader programmet til PLC'en (med genstart)           | Efter `apax make`                      |
| `apax dlplc`                 | `make` + `load`                                       | **Det typiske workflow**               |
| `apax test`                  | Kører unit-tests (AxUnit) på PC'en                    | Før du loader                          |
| `apax hw_compile`            | Kompilerer hardwarekonfigurationen                    | Efter ændringer i `hwc/`               |
| `apax hw_load`               | Loader hardwarekonfigurationen                        | Efter `hw_compile`                     |
| `apax compile_and_load_all`  | HW + SW, alt i ét                                     | Første gang / efter store ændringer    |
| `apax output_set`            | Skriver `cmdSet := TRUE` online                       | Test af udgangen                       |
| `apax output_reset`          | Skriver `cmdReset := TRUE` online                     | Test af udgangen                       |
| `apax monitor`               | Viser variablerne fra `online/watchlist.mon` løbende  | Overvågning (stop med Ctrl+C)          |
| `apax plc_run` / `plc_stop`  | Skifter PLC'ens driftstilstand                        |                                        |
| `apax plc_info`              | Viser info om PLC'en (firmware, tilstand osv.)        | Tjek af forbindelse og login           |

**Regel:** Hvis du har ændret noget i `hwc/`, skal du køre `hw_compile` + `hw_load`.
Hvis du kun har ændret noget i `src/`, er `dlplc` nok.

### Debug i IDE'en
`F5` → **"Debug live on PLC"** (fra `.vscode/launch.json`). Her kan du se variablernes værdier direkte i koden.
Programmet er bygget med `Debug: true` i `make.yml`, hvilket kræves for at debugge.

---

## 3. De filer du selv retter i

Resten (`hwc/hwc.gen/`, `hwbin/`, `out/`, `.apax/`, `apax-lock.json` og certifikaterne) laves af værktøjerne. Dem retter du ikke i hånden.

| Fil | Hvad du retter her | Kør bagefter |
|-----|--------------------|--------------|
| `apax.yml` | Variabler (IP, brugernavn, passwords), nye scripts, pakkeversioner | `apax install`, hvis du har ændret pakker |
| `.vscode/launch.json` | IP, brugernavn og password til debug og monitor i IDE'en. **Skal være de samme som i `apax.yml`** | Genindlæs vinduet |
| `hwc/Device_PLC_1.hwl.yml` | PLC-navn, IP-adresse, PROFINET-navn. Nye moduler tilføjes her | `apax hw_compile` + `apax hw_load` |
| `hwc/templates/MyPlc_Template.hwl.yml` | CPU-parametre (webserver, OPC UA, beskyttelse) og **brugere/roller** under `UserManagement` | `apax hw_compile` + `apax hw_load` |
| `src/configuration.st` | Globale variabler, I/O-adresser (`AT %I0.0`), tasks og hvilke programmer der kører | `apax dlplc` |
| `src/*.st` | Dit program og dine funktionsblokke. Nye `.st`-filer lægger du bare i `src/` | `apax dlplc` |
| `test/*.st` | Unit-tests til dine funktionsblokke | `apax test` |
| `online/watchlist.mon` | Variabler, du vil overvåge, én pr. linje. Navnene skal være de samme som i `configuration.st` | `apax monitor` |

**Godt at vide:**
- I `apax.yml` bruges `variables:` som `$NAVN` i `scripts:`. Et script køres med `apax <scriptnavn>`.
- `configuration.st` svarer til TIA Portals "PLC tags" plus OB1.
- `apax generate_PLC_template` overskriver skabelonen. Tag en kopi af dine ændringer (f.eks. `UserManagement`) først.

---

## 4. Hvad er Apax og CLI-værktøjerne?

### Apax
**Apax** er SIMATIC AX' pakkemanager og opgavekører. Den minder om `npm` fra JavaScript-verdenen.
- Den henter pakker (compiler, loader, hardwarekataloger, biblioteker) fra Siemens' registry og lægger dem i `.apax/`.
- Den kører scripts, der er defineret i `apax.yml` (`apax <script>`).
- Den gør værktøjerne i pakkerne tilgængelige som kommandoer (`sld`, `hwc`, `mon` …).

| Kommando                 | Betydning                                                  |
|--------------------------|------------------------------------------------------------|
| `apax login`             | Log ind på Siemens' registry (kræves for at hente pakker)  |
| `apax install`           | Installerer afhængighederne fra `apax.yml`/`apax-lock.json`|
| `apax update`            | Opdaterer pakkerne (inden for versionsgrænserne)           |
| `apax build` / `apax make` | Bygger projektet                                         |
| `apax test`              | Kører unit-tests                                           |
| `apax <script>`          | Kører et script fra `apax.yml`                             |
| `apax list`              | Viser installerede pakker                                  |

### CLI-værktøjerne (kommer fra pakkerne i `devDependencies`)

| Værktøj      | Pakke                   | Hvad gør det                                                        |
|--------------|-------------------------|---------------------------------------------------------------------|
| **`sld`**    | `@ax-as/s7-sdk`         | **Software Loader**: loader det kompilerede ST-program til PLC'en   |
| `hwc`        | `@ax-as/s7-sdk`         | **Hardware Compiler**: kompilerer `.hwl.yml`, opsætter sikkerhed og brugere, laver skabeloner |
| `hwld`       | `@ax-as/s7-sdk`         | **Hardware Loader**: loader hardwarekonfigurationen til PLC'en      |
| `mon`        | `@ax-as/s7-mon`         | **Monitor**: læser variabler online                                 |
| `mod`        | `@ax-as/s7-mod`         | **Modify**: skriver variabler online                                |
| `plc-info`   | `@ax-as/s7-sdk`         | Info om PLC'en og skift mellem RUN og STOP                          |
| `dcp-utility`| `@ax-as/dcp-utility`    | Finder PLC'er på netværket og tildeler IP-adresse/navn (DCP)        |

### `sld` i detaljer
```
sld load --input ./out/Build/s7 --target 192.168.1.52 --restart \
         --accept-security-disclaimer \
         --certificate certificate/reference_x509.crt \
         --username admin --password <password>
```
| Parameter                       | Betydning                                                    |
|---------------------------------|--------------------------------------------------------------|
| `--input`                       | Mappen med det kompilerede program (`SW_BIN_FOLDER`)          |
| `--target`                      | PLC'ens IP-adresse                                           |
| `--restart`                     | Sætter PLC'en i STOP, loader og starter den igen             |
| `--certificate`                 | PLC'ens offentlige certifikat (giver TLS og tillid)          |
| `--username` / `--password`     | PLC-brugeren fra brugeradministrationen                      |
| `--accept-security-disclaimer`  | Kræves for at værktøjet vil køre                             |

Hjælp til alle værktøjer: `apax <værktøj> --help`, f.eks. `apax sld --help` eller `apax hwc --help`.

---

## 5. Sikkerhed: certifikat, master-password og brugere

S7-1200 G2 kræver sikker kommunikation. Der er tre ting, der skal hænge sammen:

| Hvad                 | Hvor det sættes                          | Bruges til                                                    |
|----------------------|------------------------------------------|---------------------------------------------------------------|
| **TLS-certifikat**   | `apax create_certificate` → `certificate/` | Krypteret forbindelse; PC'en stoler på PLC'en via `.crt`     |
| **Master-password**  | `MASTER_PW` → `hwc setup-secure-communication` | Beskytter fortrolige konfigurationsdata; skal bruges ved `hw_load` |
| **PLC-bruger**       | Skabelonen (`UserManagement`) + `apax hwc_add_user` | Login ved load, monitor, modify og debug                |

**Vigtigt:**
- Brugeren/rollen defineres i `hwc/templates/MyPlc_Template.hwl.yml`, men passwordet sættes med
  `apax hwc_add_user` (og havner krypteret i `hwc/hwc.gen/`).
- **Hvis du ændrer certifikat, bruger eller password, skal du altid køre `apax hw_compile` + `apax hw_load` bagefter.**
  Ellers har PLC'en stadig de gamle oplysninger.
- Det samme brugernavn og password skal stå i **både** `apax.yml` (`USER_NAME`/`USER_PASSWORD`) **og** `.vscode/launch.json`.
- Rettigheder: Rollen skal have `ReadPlcVariables` (monitor), `WritePlcVariables` (modify) og
  `AccessProtectionFullAccess` (load).

---

## 6. Fejlfinding

| Symptom / fejlbesked | Sandsynlig årsag | Løsning |
|----------------------|------------------|---------|
| **"Monitoring could not be started: Access to PLC denied. Please adapt your login data…"** | Forkert bruger eller password i IDE'en | Tjek at `.vscode/launch.json` har samme `username`/`password` som `apax.yml`. Genindlæs vinduet (Ctrl+Shift+P → *Reload Window*). |
| Access denied, selvom passwordet er korrekt | PLC'en har stadig den gamle HW-konfiguration | `apax hw_compile` + `apax hw_load` |
| Access denied efter flere forsøg | Kontoen er midlertidigt låst efter for mange fejlede logins | Vent et par minutter, og prøv igen med det korrekte password |
| Certifikatfejl / "untrusted certificate" / TLS-fejl | Certifikatet på PC'en passer ikke til det, der er på PLC'en | Kør `apax create_certificate` → `hwc_import_certificate` → `hw_compile` → `hw_load` |
| `hw_load` fejler med en master-password-fejl | `MASTER_PW` passer ikke til det, der er på PLC'en | Brug det password, PLC'en blev sat op med, eller nulstil PLC'en til fabriksindstillinger |
| Timeout / "cannot connect" | Forkert IP, eller PC'en er på et andet subnet | `ping 192.168.1.52`. Tjek PC'ens IP og subnet. Tjek at IP'en er den samme i `apax.yml`, `hwl.yml` og `launch.json` |
| PLC'en findes ikke på netværket | PLC'en har ingen IP-adresse endnu | Brug `dcp-utility` til at finde den og tildele en IP |
| "Security disclaimer not accepted" | Flaget mangler | Sæt `ACCEPT_SECURITY_DISCLAIMER: "--accept-security-disclaimer"` |
| `hwc: command not found` (eller `sld`, `mon` …), exit code 127 | Pakkerne er ikke installeret, eller kommandoen køres fra en forkert mappe | Gå til projektmappen (hvor `apax.yml` ligger), og kør `apax install` |
| `apax install` fejler (401/403) | Du er ikke logget ind på registry | `apax login` |
| `chmod`/`.sh` virker ikke | Scriptet køres i PowerShell eller cmd | Kør i Git Bash |
| `create_certificate` fejler | `openssl` findes ikke i PATH | Installér OpenSSL, eller brug den, der følger med Git (`C:\Program Files\Git\usr\bin`) |
| Monitor viser ikke en variabel | Variablen findes ikke eller er stavet forkert i `.mon` | Navnet skal svare præcis til en `VAR_GLOBAL` i `configuration.st` |
| Programmet loades, men intet sker | PLC'en er i STOP | `apax plc_run` / `apax plc_info` |
| Compilerfejl efter opdatering | Pakkeversionerne passer ikke sammen | `apax install` igen; tjek versionerne i `apax.yml` |

### Generel fejlfinding
1. `ping <IP>`: Er der overhovedet forbindelse?
2. `apax plc_info`: Virker login og certifikat fra kommandolinjen?
   - **Ja:** Problemet ligger i IDE'en (`launch.json` eller et gemt login).
   - **Nej:** Problemet ligger i HW-konfigurationen på PLC'en. Kør `hw_compile` + `hw_load`.
3. Kig på PLC'ens LED'er og diagnosebuffer (via webserveren, hvis den er slået til).

---

## 7. Gode vaner og tips

- **Hemmeligheder:** Passwords i klartekst i `apax.yml` er kun i orden til test.
  Læg dem i en `.env`-fil (er allerede i `.gitignore`) eller i miljøvariabler, og fjern dem fra `apax.yml`.
- **Commit aldrig** `*.p12`, `*.key` eller `hwc/hwc.gen/*.SecurityConfiguration.json`. De er allerede udelukket i `.gitignore`.
- **Commit** `apax.yml`, `apax-lock.json`, `src/`, `test/`, `hwc/*.hwl.yml`, `online/`, `.vscode/` (pas på passwordet i `launch.json`).
- **Skriv en test først:** `apax test` kører på PC'en uden PLC og opdager logikfejl hurtigt.
- **Én kilde til IP-adressen:** Når du skifter IP, så husk alle 3 steder (se trin 4 i Hurtig start).
- **Ny CPU eller firmware?** Ret `PLC_ORDERNUMBER`/`PLC_VERSION`, og kør `apax generate_PLC_template`.
  *OBS:* Skabelonen overskrives, så tag en kopi af dine ændringer i `UserManagement` først.
- **Understøttet hardware:** `apax hw_supported_devices` viser, hvilke devices de installerede pakker kan håndtere.

### Struktureret Tekst (ST), mini-cheatsheet
```iecst
NAMESPACE MitNavn                      // gruppér kode
    FUNCTION_BLOCK FB_Navn             // har hukommelse (instans)
        VAR_INPUT  a : BOOL; END_VAR
        VAR_OUTPUT q : BOOL; END_VAR
        VAR        tmp : INT; END_VAR
        IF a THEN q := TRUE; ELSIF ... THEN ...; ELSE ...; END_IF;
    END_FUNCTION_BLOCK
END_NAMESPACE

USING MitNavn;                         // gør navnerummet tilgængeligt
PROGRAM Main
    VAR_EXTERNAL x : BOOL; END_VAR     // global variabel fra CONFIGURATION
    VAR fb : FB_Navn; END_VAR
    fb(a := x);                        // kald FB
END_PROGRAM
```

---

## 8. Nyttige links

- SIMATIC AX-dokumentation: <https://console.simatic-ax.siemens.io/docs>
- Cybersikkerheds-disclaimer: <https://console.simatic-ax.siemens.io/about?tab=cybersecurity>
- Siemens' GitHub-eksempler: <https://github.com/simatic-ax>

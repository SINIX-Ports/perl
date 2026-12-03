# Perl 5.10.1 für SINIX-N / Reliant UNIX (MIPS)

Perl 5.10.1 als relocatable SVR4-Pakete in drei Varianten, dazu die Man-Pages
als eigenes Paket. Gebaut auf einer SNI RM200 unter Reliant UNIX-N 5.45.

| Paket | Datei | Compiler / ABI | ARCH |
|---|---|---|---|
| SNIpl-gcc | perl-5.10.1-gcc.pkg | gcc 3.0.2, O32 | R3000 |
| SNIpl-o32 | perl-5.10.1-cds-o32.pkg | CDS++ cc, O32 | R3000 |
| SNIpl-n32 | perl-5.10.1-cds-n32.pkg | CDS++ cc, `-Klp64 -B64s` (Zeiger und `long` 64 Bit) | R4000 |
| SNIpl-MAN | perl-5.10.1-man.pkg | nur Text (man1, man3) | all |

Die `.pkg`-Dateien liegen nicht im Git. Download:
[Release v5.10.1-1](https://github.com/SINIX-Ports/perl/releases/tag/v5.10.1-1).
Prüfsummen: `pkg/SHA256SUMS`.

## Installation

Als root, Pfad absolut angeben:

    pkgadd -d <Pfad>/perl-5.10.1-gcc.pkg SNIpl-gcc
    pkgadd -d <Pfad>/perl-5.10.1-man.pkg SNIpl-MAN

Ziel ist `/opt/perl-5.10.1-<Variante>`. Die Varianten können nebeneinander
installiert sein. Ist `/opt` zu klein, vorher das Zielverzeichnis woanders
anlegen und in `/opt` einen Symlink darauf setzen; `pkgadd` folgt ihm:

    mkdir -p /home/perl/perl-5.10.1-gcc
    ln -s /home/perl/perl-5.10.1-gcc /opt/perl-5.10.1-gcc

SNIpl-MAN hängt einen markierten `MANPATH`-Block an `/etc/profile` an,
`pkgrm SNIpl-MAN` entfernt ihn wieder.

## Wichtig: LD_LIBRARY_PATH

`bin/perl` ist gegen `libperl.so` gelinkt. Durch `-Duserelocatableinc` steht
als RPATH `.../../lib/5.10.1/RM400-svr4/CORE` im Binary. Das kann der Dynamic
Linker nicht auflösen. Ohne gesetzten Suchpfad kommt deshalb
`can't find libperl.so`. Abhilfe, hier für die gcc-Variante:

    P=/opt/perl-5.10.1-gcc
    LD_LIBRARY_PATH=$P/lib/5.10.1/RM400-svr4/CORE:$LD_LIBRARY_PATH
    PATH=$P/bin:$PATH
    export LD_LIBRARY_PATH PATH

Immer nur eine Variante pro Umgebung setzen: Die Bibliothek heißt in allen
dreien `libperl.so`.

## Einschränkungen

- `ODBM_File` ist in keiner Variante nutzbar, es wurde aus der Modulliste
  genommen. Im gcc-Paket liegt noch die `ODBM_File.pm` ohne zugehörige `.so`,
  in SNIpl-MAN die passende Man-Page.
- Die O32-Varianten sind als MIPS I gekennzeichnet (`e_flags 0x00001002`).
  Auf einem R3000 und unter älteren SINIX-Versionen sind sie nicht getestet.
- Getestet sind Start, `crypt()` sowie das Laden von POSIX, Socket und
  Storable in allen drei Varianten. Die Perl-Testsuite (`make test`) ist
  nicht Teil der Bauskripte.

- Als Admin-Adresse steht `claude@rm200.nnrz.de` in der Konfiguration
  (`cf_email`, `perladmin`). Das ist nur der Benutzer auf der Baumaschine,
  keine von außen erreichbare Mailadresse. `perlbug`-Meldungen bitte nicht
  dorthin, sondern als Issue in diesem Repo.

## Inhalt

    src/        Original-Archiv perl-5.10.1.tar.gz und SHA256SUMS
    patches/    Änderung am Quellbaum (nur cds-n32: hints/svr4.sh)
    config/     endgültige config.sh je Variante, für cds-n32 auch svr4.sh
    build/      build.sh; original/ = die tatsächlich benutzten Skripte
    pkg/        mkpkg.sh, postinstall und preremove für SNIpl-MAN,
                SHA256SUMS der Pakete

## Änderungen gegenüber dem Original

Am Quellbaum ist nur `hints/svr4.sh` für cds-n32 geändert, siehe `patches/`.
Alles andere steckt in der Konfiguration. Die `config.sh` wurden nach dem
Configure-Lauf von Hand nachbearbeitet und sind deshalb maßgeblich, nicht die
Configure-Aufrufe in `build/original/`:

- alle: `-Duserelocatableinc`, `-Di_fp=undef`, ohne `ODBM_File`
- gcc: `-I/usr/include -I/usr/ucbinclude` aus `ccflags`/`cppflags` entfernt,
  sonst kollidieren die System-Header mit dem `va_arg` des gcc
- cds-n32: System-malloc (`usemymalloc=n`), ohne `-lcrypt` und `-lucb`, weil es
  davon keine passende Version gibt; `crypt()` kommt aus der libc

## Selbst bauen

Voraussetzungen: GNU make und GNU tar, für gcc der gcc 3.0.2, für die
CDS-Varianten der CDS++-Compiler mit gültiger Lizenz. Ein Schlüssel ist hier
nicht enthalten. Im `PATH` muss `make` das GNU make sein, weil die
Extensions `make -w` aufrufen; ein Wrapper genügt:

    #!/bin/sh
    exec gmake "$@"

Für cds-n32 muss außerdem `/home/claude/n32lib/libc.so` ein Symlink auf
`/usr/lib64s/libc.so.1` sein. Für einen anderen Ort den Pfad in
`config/cds-n32/config.sh` und `config/cds-n32/svr4.sh` ändern.

    TOP=/pfad/work sh build/build.sh gcc
    STAGE=/pfad/work/stage OUT=/pfad/out sh pkg/mkpkg.sh gcc man

`mkpkg.sh` am besten über `at` starten. `pkgtrans` bricht ab, wenn die
Login-Sitzung endet, und hinterlässt dann ein abgeschnittenes Paket.

**Stand der Skripte:** `pkg/mkpkg.sh` ist mit SNIpl-MAN auf der RM200
durchgelaufen. `build/build.sh` fasst die Skripte aus `build/original/`
zusammen und ist in dieser Form noch nicht komplett durchgelaufen, ein Bau
dauert auf der RM200 mehrere Stunden. Die ausgelieferten Pakete entstanden mit
den Originalskripten.

**Geprüft:** Alle 4587 Dateien aus `MANIFEST` wurden in den drei
Bau-Verzeichnissen per Prüfsumme (`sum`) mit dem Original-Archiv verglichen.
Einzige Abweichung ist `hints/svr4.sh` bei cds-n32.

## Lizenz

Perl steht wahlweise unter der GNU General Public License (Version 1 oder
später, `Copying`) oder der Artistic License (`Artistic`). Für die Skripte
und Änderungen hier gilt dasselbe. Quelle des Archivs: CPAN,
<https://www.cpan.org/src/5.0/perl-5.10.1.tar.gz>

# Checkmk extension devcontainer template

VS Code Devcontainer zum Entwickeln von Checkmk-Erweiterungen, ursprünglich auf Basis der Vorlage von [Marius Rieder](https://github.com/jiuka/).
Benötigt [VS Code](https://code.visualstudio.com/) mit der Erweiterung [Dev Containers](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers).

Die Plugins selbst liegen nicht in diesem Repository, sondern in einem gemeinsamen Plugin-Repository.

## Ordner

| Ordner | Ziel in der Site | Inhalt |
|---|---|---|
| `plugins/` | `local/lib/python3/cmk_addons/plugins` | eigene Plugins |
| `local_changes/` | `local/lib/python3/cmk/plugins` | Plugins, die mitgelieferte überschreiben |
| `nagios_plugins/` | `local/lib/nagios/plugins` | klassische Nagios-Plugins |
| `~/DevContainer/temp` (Host) | `local_temp` | Agentenausgaben zum Testen |
| `~/.claude` (Host) | `.claude` | Claude Code mit Skills |

`plugins/`, `local_changes/` und `nagios_plugins/` werden beim Start automatisch angelegt und von Git ignoriert.

## Plugins auschecken

`plugins/` und `local_changes/` sind jeweils ein Klon des Plugin-Repositorys, in dem nur die gerade benötigten Plugins ausgecheckt sind:

```bash
git clone --no-checkout <repo-url> plugins
cd plugins
git sparse-checkout set --no-cone '/<plugin>/*/'
git checkout <branch>
```

Das Muster holt nur die Unterordner. MKP, Readme und Manifest bleiben im Repository.
Liegen Python-Dateien direkt im Plugin-Ordner, kommen `'/<plugin>/*.py'` und `'/<plugin>/py.typed'` dazu.

* Weiteres Plugin dazuholen: `git sparse-checkout add '/<plugin>/*/'`
* Plugin wechseln: erst committen, dann `git sparse-checkout set --no-cone '/<anderes>/*/'` und `omd restart`
* Im Plugin-Repository muss `__pycache__/` in der `.gitignore` stehen.

## MKP bauen

Änderungen committen, dann in VS Code die Aufgabe **Build MKP** starten oder im Terminal:

```bash
cd plugins
../.devcontainer/build-mkp.sh <plugin> <version>
git commit -m "<plugin> <version>" && git push
```

Das Skript erstellt Manifest und MKP und ersetzt beide im Plugin-Repository. Der Commit bleibt Handarbeit.

**Achtung:** `mkp disable` löscht die Quelldateien im eingebundenen Ordner. Zum Abmelden eines Pakets `mkp release` verwenden.

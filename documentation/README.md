# Documentation du projet EcoDéchets

Ce dossier regroupe les livrables documentaires attendus pour le projet,
en complément du code source (`lib/`).

## Contenu

| Fichier | Description |
|---|---|
| `Documentation_Technique_EcoDechets.docx` | Document technique complet : architecture, diagrammes UML, maquettes, correspondance avec le cahier des charges |
| `diagrammes/diagramme_cas_utilisation.png` | Diagramme de cas d'utilisation (acteurs Citoyen / Agent / Admin) |
| `diagrammes/diagramme_classes.png` | Diagramme de classes (modèles, services, providers) |
| `diagrammes/generer_*.py` | Scripts Python (graphviz) ayant généré les 2 diagrammes ci-dessus — relancer après une évolution du modèle de données |
| `maquettes/0*_*.png` / `.svg` | Maquettes des 6 écrans principaux de l'application |
| `maquettes/generer_maquettes.py` | Script Python ayant généré les maquettes |
| `presentation/Presentation_EcoDechets.pptx` | Support de présentation pour la soutenance / démonstration (13 slides) |

## Régénérer les diagrammes ou maquettes

Si le modèle de données ou les écrans évoluent, ces visuels peuvent être
régénérés pour rester synchronisés avec le code :

```bash
# Diagrammes UML (nécessite graphviz : apt install graphviz, puis pip install graphviz)
cd documentation/diagrammes
python3 generer_use_case.py
python3 generer_class_diagram.py

# Maquettes (nécessite : pip install cairosvg)
cd documentation/maquettes
python3 generer_maquettes.py
```

## Utilisation pour la soutenance

1. Ouvrir `presentation/Presentation_EcoDechets.pptx` pour dérouler le support.
2. Lancer l'application réelle (`flutter run`) pour la démonstration en direct,
   en complément des maquettes présentées dans les slides.
3. Le document Word peut être exporté en PDF si le format est requis :
   ```bash
   soffice --headless --convert-to pdf Documentation_Technique_EcoDechets.docx
   ```

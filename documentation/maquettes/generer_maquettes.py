"""
Génère des maquettes (mockups) SVG des écrans principaux de l'application
EcoDéchets, dans un cadre de téléphone, puis les convertit en PNG.
"""
import cairosvg

VERT = "#2E7D32"
VERT_CLAIR = "#81C784"
ORANGE = "#EF6C00"
GRIS_FOND = "#F4F6F5"
GRIS_TEXTE = "#616161"
ROUGE = "#C62828"
BLEU = "#1565C0"
VIOLET = "#6A1B9A"

W, H = 360, 740  # dimensions internes de l'écran (dans le cadre du téléphone)


def cadre_telephone(contenu_svg, titre_barre="", statut_bar=True):
    """Enveloppe le contenu dans un cadre de smartphone avec barre de statut."""
    barre = ""
    if statut_bar:
        barre = f"""
        <rect x="0" y="0" width="{W}" height="28" fill="{VERT}"/>
        <text x="16" y="19" font-family="Helvetica" font-size="11" fill="white">9:41</text>
        <text x="{W-50}" y="19" font-family="Helvetica" font-size="11" fill="white">100%</text>
        """
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="{W+40}" height="{H+40}" viewBox="0 0 {W+40} {H+40}">
  <rect x="0" y="0" width="{W+40}" height="{H+40}" fill="#EEEEEE"/>
  <rect x="4" y="4" width="{W+32}" height="{H+32}" rx="36" fill="#1B1B1B"/>
  <rect x="20" y="20" width="{W}" height="{H}" rx="24" fill="white"/>
  <clipPath id="clip"><rect x="20" y="20" width="{W}" height="{H}" rx="24"/></clipPath>
  <g clip-path="url(#clip)" transform="translate(20,20)">
    <rect x="0" y="0" width="{W}" height="{H}" fill="{GRIS_FOND}"/>
    {barre}
    {contenu_svg}
  </g>
  <rect x="{W/2+20-30}" y="26" width="60" height="18" rx="9" fill="#1B1B1B"/>
</svg>"""


def app_bar(titre, y_offset=28, hauteur=52):
    return f"""
    <rect x="0" y="{y_offset}" width="{W}" height="{hauteur}" fill="{VERT}"/>
    <text x="{W/2}" y="{y_offset+hauteur/2+5}" font-family="Helvetica" font-size="16" font-weight="bold" fill="white" text-anchor="middle">{titre}</text>
    """


def bottom_nav(actif=0):
    items = [("Accueil", "\u2b1a"), ("Collectes", "\u25b3"), ("Signal.", "\u26a0"), ("Planning", "\u25a1"), ("Profil", "\u25cb")]
    largeur = W / len(items)
    svg = f'<rect x="0" y="{H-64}" width="{W}" height="64" fill="white" stroke="#E0E0E0" stroke-width="1"/>'
    for i, (label, icone) in enumerate(items):
        cx = largeur * i + largeur / 2
        couleur = VERT if i == actif else "#9E9E9E"
        svg += f"""
        <circle cx="{cx}" cy="{H-42}" r="10" fill="none" stroke="{couleur}" stroke-width="2"/>
        <text x="{cx}" y="{H-16}" font-family="Helvetica" font-size="9" fill="{couleur}" text-anchor="middle">{label}</text>
        """
    return svg


def badge(x, y, texte, couleur, w=None):
    w = w or (len(texte) * 6.5 + 20)
    return f"""
    <rect x="{x}" y="{y}" width="{w}" height="20" rx="10" fill="{couleur}" opacity="0.15"/>
    <text x="{x+w/2}" y="{y+14}" font-family="Helvetica" font-size="10" font-weight="bold" fill="{couleur}" text-anchor="middle">{texte}</text>
    """


def carte(x, y, w, h):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="12" fill="white" stroke="#E8E8E8" stroke-width="1"/>'


# ============================================================
# ÉCRAN 1 : Connexion
# ============================================================
def ecran_connexion():
    contenu = f"""
    <rect x="0" y="0" width="{W}" height="{H}" fill="white"/>
    <circle cx="{W/2}" cy="180" r="46" fill="{VERT}" opacity="0.12"/>
    <text x="{W/2}" y="198" font-family="Helvetica" font-size="46" text-anchor="middle">&#9851;</text>
    <text x="{W/2}" y="270" font-family="Helvetica" font-size="26" font-weight="bold" fill="{VERT}" text-anchor="middle">EcoDéchets</text>
    <text x="{W/2}" y="292" font-family="Helvetica" font-size="12" fill="{GRIS_TEXTE}" text-anchor="middle">Collecte et gestion des déchets</text>

    <rect x="28" y="330" width="{W-56}" height="46" rx="12" fill="white" stroke="#DDDDDD"/>
    <text x="44" y="358" font-family="Helvetica" font-size="12" fill="#9E9E9E">Email</text>

    <rect x="28" y="388" width="{W-56}" height="46" rx="12" fill="white" stroke="#DDDDDD"/>
    <text x="44" y="416" font-family="Helvetica" font-size="12" fill="#9E9E9E">Mot de passe</text>

    <rect x="28" y="452" width="{W-56}" height="48" rx="12" fill="{VERT}"/>
    <text x="{W/2}" y="481" font-family="Helvetica" font-size="14" font-weight="bold" fill="white" text-anchor="middle">Se connecter</text>

    <text x="{W/2}" y="524" font-family="Helvetica" font-size="12" fill="{VERT}" text-anchor="middle">Pas encore de compte ? S'inscrire</text>
    <text x="{W/2}" y="560" font-family="Helvetica" font-size="10" fill="#AAAAAA" text-anchor="middle">Compte admin de démo : admin@ecodechets.mg</text>
    """
    return cadre_telephone(contenu, statut_bar=False)


# ============================================================
# ÉCRAN 2 : Tableau de bord
# ============================================================
def ecran_dashboard():
    stats = [
        ("Demandes totales", "24", VERT),
        ("En attente", "6", ORANGE),
        ("En cours", "3", VIOLET),
        ("Dépôts signalés", "9", ORANGE),
    ]
    cartes_svg = ""
    for i, (titre, valeur, couleur) in enumerate(stats):
        cx = 16 + (i % 2) * 168
        cy = 130 + (i // 2) * 92
        cartes_svg += f"""
        {carte(cx, cy, 156, 80)}
        <circle cx="{cx+24}" cy="{cy+24}" r="14" fill="{couleur}" opacity="0.15"/>
        <circle cx="{cx+24}" cy="{cy+24}" r="4" fill="{couleur}"/>
        <text x="{cx+16}" y="{cy+56}" font-family="Helvetica" font-size="20" font-weight="bold" fill="#212121">{valeur}</text>
        <text x="{cx+16}" y="{cy+72}" font-family="Helvetica" font-size="9" fill="{GRIS_TEXTE}">{titre}</text>
        """

    contenu = f"""
    {app_bar('Tableau de bord')}
    <text x="20" y="102" font-family="Helvetica" font-size="17" font-weight="bold" fill="#212121">Bonjour, Rina 👋</text>
    <text x="20" y="120" font-family="Helvetica" font-size="11" fill="{GRIS_TEXTE}">Voici un aperçu de votre activité</text>
    {cartes_svg}
    <text x="20" y="340" font-family="Helvetica" font-size="13" font-weight="bold" fill="#212121">Répartition des collectes</text>
    <circle cx="{W/2}" cy="420" r="60" fill="none" stroke="{ORANGE}" stroke-width="22" stroke-dasharray="70 220" transform="rotate(-90 {W/2} 420)"/>
    <circle cx="{W/2}" cy="420" r="60" fill="none" stroke="{VIOLET}" stroke-width="22" stroke-dasharray="60 230" stroke-dashoffset="-70" transform="rotate(-90 {W/2} 420)"/>
    <circle cx="{W/2}" cy="420" r="60" fill="none" stroke="{VERT}" stroke-width="22" stroke-dasharray="150 140" stroke-dashoffset="-130" transform="rotate(-90 {W/2} 420)"/>
    <text x="20" y="512" font-family="Helvetica" font-size="13" font-weight="bold" fill="#212121">Actions rapides</text>
    <rect x="20" y="528" width="152" height="60" rx="10" fill="white" stroke="{VERT}"/>
    <text x="96" y="554" font-family="Helvetica" font-size="10" fill="{VERT}" text-anchor="middle">+ Demander</text>
    <text x="96" y="570" font-family="Helvetica" font-size="10" fill="{VERT}" text-anchor="middle">une collecte</text>
    <rect x="188" y="528" width="152" height="60" rx="10" fill="white" stroke="{ORANGE}"/>
    <text x="264" y="554" font-family="Helvetica" font-size="10" fill="{ORANGE}" text-anchor="middle">⚠ Signaler un</text>
    <text x="264" y="570" font-family="Helvetica" font-size="10" fill="{ORANGE}" text-anchor="middle">dépôt sauvage</text>
    {bottom_nav(0)}
    """
    return cadre_telephone(contenu)


# ============================================================
# ÉCRAN 3 : Formulaire de demande de collecte
# ============================================================
def ecran_formulaire_collecte():
    def champ(y, label, valeur, hauteur=46):
        return f"""
        <rect x="20" y="{y}" width="{W-40}" height="{hauteur}" rx="10" fill="white" stroke="#DDDDDD"/>
        <text x="34" y="{y+16}" font-family="Helvetica" font-size="9" fill="#9E9E9E">{label}</text>
        <text x="34" y="{y+34}" font-family="Helvetica" font-size="12" fill="#212121">{valeur}</text>
        """
    contenu = f"""
    {app_bar('Nouvelle demande de collecte')}
    {champ(96, 'Type de déchet', 'Ménager ▾')}
    {champ(154, 'Adresse de collecte', 'Lot II M 45 Ter, Antananarivo')}
    <rect x="20" y="212" width="{W-40}" height="42" rx="10" fill="white" stroke="{VERT}"/>
    <text x="34" y="238" font-family="Helvetica" font-size="11" fill="{VERT}">📍 Position: -18.8792, 47.5079</text>
    {champ(266, 'Date souhaitée', '18/08/2026')}
    <rect x="20" y="324" width="{W-40}" height="90" rx="10" fill="white" stroke="#DDDDDD"/>
    <text x="34" y="340" font-family="Helvetica" font-size="9" fill="#9E9E9E">Description</text>
    <text x="34" y="358" font-family="Helvetica" font-size="11" fill="#212121">2 sacs de déchets ménagers,</text>
    <text x="34" y="374" font-family="Helvetica" font-size="11" fill="#212121">encombrant (vieux meuble)</text>
    <rect x="20" y="440" width="{W-40}" height="48" rx="12" fill="{VERT}"/>
    <text x="{W/2}" y="469" font-family="Helvetica" font-size="14" font-weight="bold" fill="white" text-anchor="middle">Envoyer la demande</text>
    """
    return cadre_telephone(contenu)


# ============================================================
# ÉCRAN 4 : Liste des signalements (dépôts sauvages)
# ============================================================
def ecran_signalements():
    items = [
        ("Dépôt d'ordures près du marché", "12/08/2026", "Élevée", ROUGE, "Signalé", ORANGE),
        ("Sacs plastiques bord de route", "10/08/2026", "Moyenne", ORANGE, "Vérifié", BLEU),
        ("Déchets de chantier abandonnés", "05/08/2026", "Faible", VERT, "Traité", VERT),
    ]
    cartes_svg = ""
    for i, (desc, date, gravite, cg, statut, cs) in enumerate(items):
        y = 150 + i * 96
        cartes_svg += f"""
        {carte(16, y, W-32, 84)}
        <circle cx="46" cy="{y+28}" r="18" fill="{ORANGE}" opacity="0.15"/>
        <text x="46" y="{y+34}" font-family="Helvetica" font-size="14" text-anchor="middle">⚠</text>
        <text x="76" y="{y+26}" font-family="Helvetica" font-size="11" font-weight="bold" fill="#212121">{desc[:26]}</text>
        <text x="76" y="{y+42}" font-family="Helvetica" font-size="9" fill="{GRIS_TEXTE}">Signalé le {date}</text>
        {badge(76, y+52, gravite, cg, 60)}
        {badge(144, y+52, statut, cs, 60)}
        """
    contenu = f"""
    {app_bar('Dépôts sauvages signalés')}
    <rect x="16" y="92" width="{W-32}" height="40" rx="10" fill="white" stroke="#DDDDDD"/>
    <text x="32" y="117" font-family="Helvetica" font-size="11" fill="#9E9E9E">🔍  Rechercher un signalement...</text>
    {cartes_svg}
    <circle cx="{W-44}" cy="{H-90}" r="26" fill="{ORANGE}"/>
    <text x="{W-44}" y="{H-84}" font-family="Helvetica" font-size="16" fill="white" text-anchor="middle">+</text>
    {bottom_nav(2)}
    """
    return cadre_telephone(contenu)


# ============================================================
# ÉCRAN 5 : Planning des collectes
# ============================================================
def ecran_planning():
    items = [
        ("Antaninarenina", "Lun 18/08 à 07:00", "Camion 4T-102"),
        ("Ankorondrano", "Lun 18/08 à 09:30", "Camion 4T-088"),
        ("Analakely", "Mar 19/08 à 07:00", "Benne 2T-021"),
    ]
    cartes_svg = ""
    for i, (zone, date, vehicule) in enumerate(items):
        y = 100 + i * 88
        cartes_svg += f"""
        {carte(16, y, W-32, 76)}
        <circle cx="46" cy="{y+38}" r="18" fill="{VERT}" opacity="0.15"/>
        <text x="46" y="{y+44}" font-family="Helvetica" font-size="14" text-anchor="middle">🚛</text>
        <text x="76" y="{y+30}" font-family="Helvetica" font-size="12" font-weight="bold" fill="#212121">{zone}</text>
        <text x="76" y="{y+48}" font-family="Helvetica" font-size="9" fill="{GRIS_TEXTE}">{date}</text>
        <text x="76" y="{y+62}" font-family="Helvetica" font-size="9" fill="{GRIS_TEXTE}">Véhicule: {vehicule}</text>
        """
    contenu = f"""
    {app_bar('Planning des collectes')}
    {cartes_svg}
    <circle cx="{W-44}" cy="{H-90}" r="26" fill="{VERT}"/>
    <text x="{W-44}" y="{H-84}" font-family="Helvetica" font-size="16" fill="white" text-anchor="middle">+</text>
    {bottom_nav(3)}
    """
    return cadre_telephone(contenu)


# ============================================================
# ÉCRAN 6 : Détail d'une demande / suivi de collecte
# ============================================================
def ecran_detail_suivi():
    statuts = ["En attente", "Planifiée", "En cours", "Terminée", "Annulée"]
    chips = ""
    for i, s in enumerate(statuts):
        x = 20 + (i % 3) * 112
        y = 470 + (i // 3) * 40
        actif = i == 2
        fill = VERT if actif else "white"
        stroke = VERT
        couleur_txt = "white" if actif else VERT
        chips += f"""
        <rect x="{x}" y="{y}" width="104" height="30" rx="15" fill="{fill}" stroke="{stroke}"/>
        <text x="{x+52}" y="{y+19}" font-family="Helvetica" font-size="9" fill="{couleur_txt}" text-anchor="middle">{s}</text>
        """
    contenu = f"""
    {app_bar('Détail de la demande')}
    <text x="20" y="112" font-family="Helvetica" font-size="18" font-weight="bold" fill="#212121">Ménager</text>
    {badge(W-110, 96, 'En cours', VIOLET, 90)}

    <text x="20" y="150" font-family="Helvetica" font-size="9" fill="#9E9E9E">Adresse</text>
    <text x="20" y="168" font-family="Helvetica" font-size="12" fill="#212121">Lot II M 45 Ter, Antananarivo</text>

    <text x="20" y="198" font-family="Helvetica" font-size="9" fill="#9E9E9E">Coordonnées GPS</text>
    <text x="20" y="216" font-family="Helvetica" font-size="12" fill="#212121">-18.87920, 47.50790</text>

    <text x="20" y="246" font-family="Helvetica" font-size="9" fill="#9E9E9E">Date souhaitée</text>
    <text x="20" y="264" font-family="Helvetica" font-size="12" fill="#212121">18/08/2026</text>

    <line x1="20" y1="290" x2="{W-20}" y2="290" stroke="#E0E0E0"/>
    <text x="20" y="318" font-family="Helvetica" font-size="13" font-weight="bold" fill="#212121">Suivi de la collecte</text>
    <text x="20" y="336" font-family="Helvetica" font-size="10" fill="{GRIS_TEXTE}">Réservé aux agents / administrateurs</text>

    {chips}
    """
    return cadre_telephone(contenu)


# --- Génération de tous les écrans ---
ecrans = {
    "01_connexion": ecran_connexion(),
    "02_tableau_de_bord": ecran_dashboard(),
    "03_formulaire_collecte": ecran_formulaire_collecte(),
    "04_liste_signalements": ecran_signalements(),
    "05_planning": ecran_planning(),
    "06_detail_suivi": ecran_detail_suivi(),
}

for nom, svg in ecrans.items():
    with open(f"{nom}.svg", "w") as f:
        f.write(svg)
    cairosvg.svg2png(bytestring=svg.encode(), write_to=f"{nom}.png", scale=2)
    print(f"{nom}.png généré")

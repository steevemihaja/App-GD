"""
Génère le diagramme de cas d'utilisation UML de l'application EcoDéchets.
Acteurs : Citoyen, Agent de collecte, Administrateur.
"""
import graphviz

dot = graphviz.Digraph('cas_utilisation', format='png')
dot.attr(rankdir='LR', splines='true', nodesep='0.55', ranksep='1.1', bgcolor='white')
dot.attr('graph', fontname='Helvetica', fontsize='16', label='Diagramme de cas d\'utilisation - EcoDéchets',
          labelloc='t', fontcolor='#2E7D32')

# --- Acteurs (à gauche / droite) ---
dot.attr('node', shape='none', fontname='Helvetica-Bold', fontsize='12')
acteur_svg = lambda nom: f"""<
<TABLE BORDER="0" CELLBORDER="0" CELLSPACING="0">
<TR><TD><FONT POINT-SIZE="30">&#128100;</FONT></TD></TR>
<TR><TD>{nom.replace(chr(10), '<BR/>')}</TD></TR>
</TABLE>>"""

dot.node('Citoyen', label=acteur_svg('Citoyen'))
dot.node('Agent', label=acteur_svg('Agent de\ncollecte'))
dot.node('Admin', label=acteur_svg('Administrateur'))

# --- Système (grand rectangle contenant les cas d'utilisation) ---
with dot.subgraph(name='cluster_systeme') as c:
    c.attr(label='Application EcoDéchets', style='rounded', color='#2E7D32', fontname='Helvetica-Bold',
           fontsize='13', fontcolor='#2E7D32', bgcolor='#F4F6F5', penwidth='2')
    c.attr('node', shape='ellipse', style='filled', fillcolor='white', color='#2E7D32',
           fontname='Helvetica', fontsize='10', width='2.0', height='0.6')

    # Cas communs
    c.node('UC_Auth', 'S\'inscrire / Se connecter')
    c.node('UC_Profil', 'Gérer son profil')

    # Cas Citoyen
    c.node('UC_Demander', 'Demander une collecte')
    c.node('UC_Localiser', 'Se géolocaliser')
    c.node('UC_ModifierDemande', 'Modifier / Annuler\nsa demande')
    c.node('UC_Signaler', 'Signaler un dépôt\nsauvage')
    c.node('UC_Photo', 'Joindre une photo')
    c.node('UC_SuivreDemandes', 'Suivre l\'état de\nses demandes')
    c.node('UC_Rechercher', 'Rechercher / Filtrer\nles demandes')
    c.node('UC_Notif', 'Recevoir des\nnotifications')

    # Cas Agent
    c.node('UC_Planning', 'Consulter son planning')
    c.node('UC_MajStatut', 'Mettre à jour le statut\nd\'une collecte')
    c.node('UC_TraiterSignal', 'Vérifier / Traiter un\nsignalement')

    # Cas Admin
    c.node('UC_GererPlanning', 'Créer / Modifier le\nplanning des tournées')
    c.node('UC_AssignerAgent', 'Assigner un agent')
    c.node('UC_Dashboard', 'Consulter le tableau\nde bord (statistiques)')
    c.node('UC_GererUtilisateurs', 'Superviser les\nutilisateurs et rôles')

    # Relations include
    c.edge('UC_Demander', 'UC_Localiser', label='«include»', style='dashed', fontsize='9', fontname='Helvetica-Oblique')
    c.edge('UC_Signaler', 'UC_Localiser', label='«include»', style='dashed', fontsize='9', fontname='Helvetica-Oblique')
    c.edge('UC_Signaler', 'UC_Photo', label='«extend»', style='dashed', fontsize='9', fontname='Helvetica-Oblique')
    c.edge('UC_MajStatut', 'UC_Notif', label='«include»', style='dashed', fontsize='9', fontname='Helvetica-Oblique')

# --- Associations Acteur -> Cas d'utilisation ---
dot.attr('edge', color='#616161', fontname='Helvetica', fontsize='9')

for uc in ['UC_Auth', 'UC_Profil', 'UC_Demander', 'UC_ModifierDemande', 'UC_Signaler',
           'UC_SuivreDemandes', 'UC_Rechercher', 'UC_Notif']:
    dot.edge('Citoyen', uc)

for uc in ['UC_Auth', 'UC_Profil', 'UC_Planning', 'UC_MajStatut', 'UC_TraiterSignal', 'UC_Rechercher']:
    dot.edge('Agent', uc)

for uc in ['UC_Auth', 'UC_Profil', 'UC_GererPlanning', 'UC_AssignerAgent', 'UC_Dashboard',
           'UC_GererUtilisateurs', 'UC_MajStatut', 'UC_TraiterSignal']:
    dot.edge('Admin', uc)

dot.render('diagramme_cas_utilisation', cleanup=True)
print("OK")

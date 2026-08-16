"""
Génère le diagramme de classes UML de l'application EcoDéchets,
reflétant fidèlement les modèles Dart du projet (lib/models/).
"""
import graphviz

dot = graphviz.Digraph('classes', format='png')
dot.attr(rankdir='TB', splines='spline', nodesep='0.7', ranksep='0.9', bgcolor='white')
dot.attr('graph', fontname='Helvetica', fontsize='16', label='Diagramme de classes - EcoDéchets',
          labelloc='t', fontcolor='#2E7D32')
dot.attr('node', shape='none', fontname='Helvetica', fontsize='10')
dot.attr('edge', fontname='Helvetica', fontsize='9', color='#424242')

def _echapper(texte):
    return texte.replace('&', '&amp;').replace('<', '&lt;').replace('>', '&gt;')

def classe_uml(nom, attributs, methodes=None, couleur='#2E7D32'):
    lignes_attr = ''.join(f'<TR><TD ALIGN="LEFT">{_echapper(a)}</TD></TR>' for a in attributs)
    lignes_meth = ''
    if methodes:
        lignes_meth = ''.join(f'<TR><TD ALIGN="LEFT">{_echapper(m)}</TD></TR>' for m in methodes)
    sep_meth = f'<TR><TD><FONT POINT-SIZE="1"> </FONT></TD></TR>{lignes_meth}' if methodes else ''
    return f"""<
<TABLE BORDER="1" CELLBORDER="0" CELLSPACING="0" CELLPADDING="4" COLOR="{couleur}">
<TR><TD BGCOLOR="{couleur}"><FONT COLOR="white"><B>{_echapper(nom).replace(chr(10), '&lt;BR/&gt;').replace('&lt;BR/&gt;', '<BR/>')}</B></FONT></TD></TR>
<TR><TD><FONT POINT-SIZE="1"> </FONT></TD></TR>
{lignes_attr}
{sep_meth}
</TABLE>>"""

# --- Classe Utilisateur ---
dot.node('Utilisateur', classe_uml('Utilisateur', [
    '- id : int?',
    '- nom : String',
    '- email : String',
    '- motDePasseHash : String',
    '- telephone : String',
    '- role : RoleUtilisateur',
    '- dateCreation : DateTime',
], ['+ toMap() : Map', '+ fromMap(map) : Utilisateur', '+ copyWith(...) : Utilisateur']))

dot.node('RoleUtilisateur', classe_uml('«enum» RoleUtilisateur', [
    'citoyen', 'agent', 'admin',
], couleur='#EF6C00'))

# --- Classe DemandeCollecte ---
dot.node('DemandeCollecte', classe_uml('DemandeCollecte', [
    '- id : int?',
    '- utilisateurId : int',
    '- typeDechet : TypeDechet',
    '- adresse : String',
    '- latitude : double?',
    '- longitude : double?',
    '- dateSouhaitee : DateTime',
    '- description : String',
    '- statut : StatutCollecte',
    '- dateCreation : DateTime',
    '- agentId : int?',
], ['+ toMap() : Map', '+ fromMap(map) : DemandeCollecte', '+ copyWith(...) : DemandeCollecte']))

dot.node('TypeDechet', classe_uml('«enum» TypeDechet', [
    'menager', 'plastique', 'verre', 'organique', 'electronique', 'encombrant', 'autre',
], couleur='#EF6C00'))

dot.node('StatutCollecte', classe_uml('«enum» StatutCollecte', [
    'enAttente', 'planifiee', 'enCours', 'terminee', 'annulee',
], couleur='#EF6C00'))

# --- Classe DepotSauvage ---
dot.node('DepotSauvage', classe_uml('DepotSauvage', [
    '- id : int?',
    '- utilisateurId : int',
    '- description : String',
    '- latitude : double',
    '- longitude : double',
    '- adresseApproximative : String',
    '- gravite : GraviteDepot',
    '- statut : StatutSignalement',
    '- photoPath : String?',
    '- dateSignalement : DateTime',
], ['+ toMap() : Map', '+ fromMap(map) : DepotSauvage', '+ copyWith(...) : DepotSauvage']))

dot.node('GraviteDepot', classe_uml('«enum» GraviteDepot', [
    'faible', 'moyenne', 'elevee',
], couleur='#EF6C00'))

dot.node('StatutSignalement', classe_uml('«enum» StatutSignalement', [
    'signale', 'verifie', 'traite', 'rejete',
], couleur='#EF6C00'))

# --- Classe PlanningCollecte ---
dot.node('PlanningCollecte', classe_uml('PlanningCollecte', [
    '- id : int?',
    '- zone : String',
    '- dateHeure : DateTime',
    '- agentId : int',
    '- vehicule : String',
    '- demandeIds : List<int>',
    '- notes : String',
], ['+ toMap() : Map', '+ fromMap(map) : PlanningCollecte', '+ copyWith(...) : PlanningCollecte']))

# --- Services (couche accès aux données) ---
dot.node('DatabaseService', classe_uml('DatabaseService', [
    '- _database : Database?',
], ['+ database : Future<Database>', '+ close() : Future<void>'], couleur='#1565C0'))

dot.node('AuthService', classe_uml('AuthService', [], [
    '+ inscrire(...) : Future<Utilisateur>',
    '+ connecter(email, mdp) : Future<Utilisateur>',
    '+ deconnecter() : Future<void>',
    '+ utilisateurConnecte() : Future<Utilisateur?>',
    '+ listerAgents() : Future<List<Utilisateur>>',
], couleur='#1565C0'))

dot.node('CollecteService', classe_uml('CollecteService', [], [
    '+ creer(demande) : Future<int>',
    '+ listerToutes() : Future<List>',
    '+ rechercher(...) : Future<List>',
    '+ modifier(demande) : Future<int>',
    '+ changerStatut(id, statut) : Future<int>',
    '+ supprimer(id) : Future<int>',
], couleur='#1565C0'))

dot.node('DepotService', classe_uml('DepotService', [], [
    '+ creer(depot) : Future<int>',
    '+ listerTous() : Future<List>',
    '+ rechercher(...) : Future<List>',
    '+ changerStatut(id, statut) : Future<int>',
    '+ supprimer(id) : Future<int>',
], couleur='#1565C0'))

dot.node('PlanningService', classe_uml('PlanningService', [], [
    '+ creer(planning) : Future<int>',
    '+ listerTous() : Future<List>',
    '+ listerParAgent(id) : Future<List>',
    '+ modifier(planning) : Future<int>',
    '+ supprimer(id) : Future<int>',
], couleur='#1565C0'))

dot.node('GeolocalisationService', classe_uml('GeolocalisationService', [], [
    '+ obtenirPositionActuelle() : Future<Position>',
    '+ calculerDistanceMetres(...) : double',
], couleur='#1565C0'))

dot.node('NotificationService', classe_uml('NotificationService', [], [
    '+ initialiser() : Future<void>',
    '+ afficherNotification(titre, corps) : Future<void>',
], couleur='#1565C0'))

# --- Providers (gestion d'état) ---
dot.node('AuthProvider', classe_uml('AuthProvider\n(ChangeNotifier)', [
    '- utilisateur : Utilisateur?',
    '- etat : EtatAuth',
], ['+ connecter(...)', '+ inscrire(...)', '+ deconnecter()'], couleur='#6A1B9A'))

dot.node('CollecteProvider', classe_uml('CollecteProvider\n(ChangeNotifier)', [
    '- demandes : List<DemandeCollecte>',
    '- etat : EtatChargement',
], ['+ charger(...)', '+ creerDemande(...)', '+ changerStatut(...)'], couleur='#6A1B9A'))

dot.node('DepotProvider', classe_uml('DepotProvider\n(ChangeNotifier)', [
    '- depots : List<DepotSauvage>',
    '- etat : EtatChargement',
], ['+ charger()', '+ signaler(...)', '+ changerStatut(...)'], couleur='#6A1B9A'))

dot.node('PlanningProvider', classe_uml('PlanningProvider\n(ChangeNotifier)', [
    '- plannings : List<PlanningCollecte>',
], ['+ charger(...)', '+ creer(...)', '+ modifier(...)'], couleur='#6A1B9A'))

# --- Relations entre entités (associations UML) ---
dot.edge('Utilisateur', 'RoleUtilisateur', label='possède', arrowhead='vee')
dot.edge('DemandeCollecte', 'Utilisateur', label='émise par\n(1..*  -  1)', arrowhead='vee')
dot.edge('DemandeCollecte', 'TypeDechet', arrowhead='vee')
dot.edge('DemandeCollecte', 'StatutCollecte', arrowhead='vee')
dot.edge('DepotSauvage', 'Utilisateur', label='signalé par\n(1..*  -  1)', arrowhead='vee')
dot.edge('DepotSauvage', 'GraviteDepot', arrowhead='vee')
dot.edge('DepotSauvage', 'StatutSignalement', arrowhead='vee')
dot.edge('PlanningCollecte', 'Utilisateur', label='assigné à\n(1..*  -  1 agent)', arrowhead='vee')
dot.edge('PlanningCollecte', 'DemandeCollecte', label='regroupe\n(0..*)', arrowhead='vee', style='dashed')

# --- Relations services -> base de données ---
dot.edge('AuthService', 'DatabaseService', label='utilise', style='dotted', arrowhead='open')
dot.edge('CollecteService', 'DatabaseService', label='utilise', style='dotted', arrowhead='open')
dot.edge('DepotService', 'DatabaseService', label='utilise', style='dotted', arrowhead='open')
dot.edge('PlanningService', 'DatabaseService', label='utilise', style='dotted', arrowhead='open')

# --- Relations providers -> services ---
dot.edge('AuthProvider', 'AuthService', label='utilise', style='dotted', arrowhead='open')
dot.edge('CollecteProvider', 'CollecteService', label='utilise', style='dotted', arrowhead='open')
dot.edge('CollecteProvider', 'NotificationService', label='utilise', style='dotted', arrowhead='open')
dot.edge('DepotProvider', 'DepotService', label='utilise', style='dotted', arrowhead='open')
dot.edge('DepotProvider', 'NotificationService', label='utilise', style='dotted', arrowhead='open')
dot.edge('PlanningProvider', 'PlanningService', label='utilise', style='dotted', arrowhead='open')

# --- Providers -> modèles gérés ---
dot.edge('CollecteProvider', 'DemandeCollecte', label='gère', style='dashed', arrowhead='open')
dot.edge('DepotProvider', 'DepotSauvage', label='gère', style='dashed', arrowhead='open')
dot.edge('PlanningProvider', 'PlanningCollecte', label='gère', style='dashed', arrowhead='open')
dot.edge('AuthProvider', 'Utilisateur', label='gère', style='dashed', arrowhead='open')

dot.render('diagramme_classes', cleanup=True)
print("OK")

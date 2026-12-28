"""Accès MySQL pour les membres (SELECT sur v_membres_comptes / CALL sp_inscrire_membre_et_compte)."""
from mysql.connector.cursor import MySQLCursorDict


def list_membres_comptes(conn,limit: int = 50,offset: int = 0,) -> list[dict]:
    query = """
        SELECT *
        FROM v_membres_comptes
        LIMIT %s OFFSET %s
    """
    with conn.cursor(dictionary=True) as cursor:
        cursor.execute(query, (limit, offset))
        rows: list[dict] = cursor.fetchall()
        return rows

def get_membre_by_id(conn, membre_id: int) -> dict | None:
    query = """
        SELECT id_membre, nom, prenom, email, role, statut_compte
        FROM v_membres_comptes
        WHERE id_membre = %s
    """
    with conn.cursor(dictionary=True) as cursor:
        cursor.execute(query, (membre_id,))
        return cursor.fetchone() #retourne un dict si le membre existe si non il retourne None


#fonction  pour faire l inscripption d un membre dans les deux tableau 
# membre + compt_etulisateur on etulser la procedure definie dans DB_procedure

def inscrire_membre_et_compte(
    conn,
    nom: str,
    prenom: str,
    email: str,
    annee_etude: str,
    instance: str,
    role_titre: str,
    login: str,
    password_hash: str,
) -> int:
    with conn.cursor() as cursor:
        cursor.execute("SET @out_id_membre = 0")
        cursor.callproc(
            "sp_inscrire_membre_et_compte",
            (
                nom,
                prenom,
                email,
                annee_etude,
                instance,
                role_titre,
                login,
                password_hash,
                0,
            ),
        )
        # executer une requete de verificaiton pour tester est ce quel a procedure est 
        # bien fonctionne
        cursor.execute(
            """
            SELECT id_membre
            FROM membre
            WHERE email = %s
            ORDER BY id_membre DESC
            LIMIT 1
            """,
            (email,),
        )
        row = cursor.fetchone() # return 
        if not row:
            raise RuntimeError("Impossible de récupérer l'identifiant du membre créé")
        return int(row[0])
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
""""Ce qui se passe réellement quand tu fais return get_membres(...)
membre_repo.py récupère une list[dict] depuis MySQL (v_membres_comptes).

membre_service.py renvoie cette list[dict] telle quelle.

membres.py la retourne à FastAPI.

FastAPI voit response_model=list[MembreCompteOut], valide/filtre chaque dictionnaire avec Pydantic, 
puis sérialise le tout en JSON avec l'en-tête Content-Type: application/json."""
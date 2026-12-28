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

    """"Ce qui se passe réellement quand tu fais return get_membres(...)
membre_repo.py récupère une list[dict] depuis MySQL (v_membres_comptes).

membre_service.py renvoie cette list[dict] telle quelle.

membres.py la retourne à FastAPI.

FastAPI voit response_model=list[MembreCompteOut], valide/filtre chaque dictionnaire avec Pydantic, 
puis sérialise le tout en JSON avec l'en-tête Content-Type: application/json."""
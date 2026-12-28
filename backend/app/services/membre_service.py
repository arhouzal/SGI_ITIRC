"""Logique métier des membres (hachage du mot de passe à l'inscription, orchestration repository)."""
from app.repositories.membre_repo import list_membres_comptes,get_membre_by_id


def get_membres(conn, limit: int = 50, offset: int = 0) -> list[dict]:
    safe_limit = max(1, min(limit, 100))
    safe_offset = max(0, offset)
    return list_membres_comptes(conn=conn, limit=safe_limit, offset=safe_offset)


class MembreNotFoundError(Exception):
    """Levée quand aucun membre ne correspond à l'identifiant demandé."""
def get_membre(conn, membre_id: int) -> dict:
    membre = get_membre_by_id(conn=conn, membre_id=membre_id)
    if membre is None:
        raise MembreNotFoundError(f"Membre {membre_id} introuvable")
    return membre
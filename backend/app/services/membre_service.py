"""Logique métier des membres (hachage du mot de passe à l'inscription, orchestration repository)."""
from app.repositories.membre_repo import list_membres_comptes


def get_membres(conn, limit: int = 50, offset: int = 0) -> list[dict]:
    safe_limit = max(1, min(limit, 100))
    safe_offset = max(0, offset)
    return list_membres_comptes(conn=conn, limit=safe_limit, offset=safe_offset)
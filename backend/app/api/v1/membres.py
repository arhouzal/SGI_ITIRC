"""Endpoints des membres (/membres : lecture via vue + inscription via procédure stockée)."""
from fastapi import APIRouter, Depends, HTTPException, Query
from mysql.connector import Error as MySQLError

from app.core.database import get_db
from app.schemas.membre import MembreCompteOut
from app.services.membre_service import get_membres

router = APIRouter(prefix="/api/v1/membres", tags=["Membres"])


@router.get("", response_model=list[MembreCompteOut])
def read_membres(
    limit: int = Query(default=50, ge=1, le=100),
    offset: int = Query(default=0, ge=0),
    conn=Depends(get_db),
):
    try:
        return get_membres(conn=conn, limit=limit, offset=offset)
    except MySQLError as exc:
        raise HTTPException(status_code=503, detail=f"Erreur SQL : {exc.msg}")
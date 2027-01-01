"""Endpoints des membres (/membres : lecture via vue + inscription via procédure stockée)."""
from fastapi import APIRouter, Depends, HTTPException, Query
from mysql.connector import Error as MySQLError

from app.core.database import get_db
from app.schemas.membre import MembreCompteOut
from app.services.membre_service import *

router = APIRouter(prefix="/api/v1/membres", tags=["Membres"])


@router.get("", response_model=list[MembreCompteOut])
def read_membres(
    limit: int = Query(default=50, ge=1, le=100),
    offset: int = Query(default=0, ge=0),
    conn=Depends(get_db),
):
    try:
        return get_membres(conn=conn, limit=limit, offset=offset)  # fastapi transforme d une manierre automatique la liste des dic en format json 
    except MySQLError as exc:
        raise HTTPException(status_code=503, detail=f"Erreur SQL : {exc.msg}")

@router.get("/{membre_id}", response_model=MembreCompteOut)
def read_membre( membre_id: int,conn=Depends(get_db),):
    try:
        return get_membre(conn=conn, membre_id=membre_id)
    except MembreNotFoundError as exc:
        raise HTTPException(status_code=404, detail=str(exc))
    except MySQLError as exc:
        raise HTTPException(status_code=503, detail=f"Erreur SQL : {exc.msg}")


@router.post("", response_model=MembreCompteOut, status_code=status.HTTP_201_CREATED)
def add_membre(
    payload: MembreCreate,
    conn=Depends(get_db),
):
    try:
        return create_membre(conn=conn, data=payload)
    except MembreAlreadyExistsError as exc:
        raise HTTPException(status_code=409, detail=str(exc))
    except MySQLError as exc:
        raise HTTPException(status_code=503, detail=f"Erreur SQL : {exc.msg}")    

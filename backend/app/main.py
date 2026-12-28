"""Point d'entrée de l'application FastAPI (instance app, CORS, montage des routers)."""
from fastapi import Depends, FastAPI, HTTPException
from mysql.connector import Error as MySQLError

from app.core.database import get_db


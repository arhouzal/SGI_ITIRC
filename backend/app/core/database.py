"""Connexion MySQL : gestion du pool de connexions et dépendance get_db pour FastAPI."""
from collections.abc import Generator
from mysql.connector import pooling
from app.core.config import settings


# definition du pool des connexions que on possede 
db_pool = pooling.MySQLConnectionPool(
    pool_name="itirc_pool",
    pool_size=5,
    pool_reset_session=True,
    host=settings.DB_HOST,
    port=settings.DB_PORT,
    database=settings.DB_NAME,
    user=settings.DB_USER,
    password=settings.DB_PASSWORD,
)

# definition de la focntion qui donne a chaque fois une connextion a la base de donnee 
# avec le principe de yield 
def get_db() -> Generator:
    conn = db_pool.get_connection()
    try:
        yield conn
    finally:
        conn.close()



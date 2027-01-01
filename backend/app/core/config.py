from pathlib import Path
from pydantic_settings import BaseSettings, SettingsConfigDict

#config.py sert à créer une seule variable globale (settings) qui 
#regroupe tous les paramètres de ton application (connexion MySQL, JWT, etc.).

# Remonte de app/core/config.py jusqu'au dossier backend pour on peut acceder au fichier .env
BASE_DIR = Path(__file__).resolve().parents[2]


class Settings(BaseSettings):
    # Paramètres MySQL (avec valeurs par défaut pour le local)
    DB_HOST: str = "127.0.0.1"
    DB_PORT: int = 3306
    DB_NAME: str = "itirc_sgi"

    # Identifiants obligatoires (aucune valeur par défaut)
    DB_USER: str
    DB_PASSWORD: str

    # Paramètres JWT obligatoires / par défaut
    JWT_SECRET: str
    JWT_ALGORITHM: str = "HS256"
    JWT_EXPIRE_MINUTES: int = 60

    model_config = SettingsConfigDict(
        env_file=BASE_DIR / ".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )


settings = Settings()  # cree une instance que on l import ensuite partout dans le projet 
                       # from app.core.config import settings poour acceder au 
                       # settings.DB_host et settings.JWT_SECRET 

#---------------- aleternatife de code ----------------------
#def get_connection():
#    conn = mysql.connector.connect(
 #       host="127.0.0.1",
  #      port=3306,
   #     user="root",
    #    password="ton_mot_de_passe",
    #    database="itirc_sgi"
 #   )
 #   return conn





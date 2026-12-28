"""Schémas Pydantic pour les membres (validation des entrées d'inscription et réponses JSON)."""
from pydantic import BaseModel, ConfigDict


class MembreCompteOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id_membre: int
    nom: str
    prenom: str
    email: str | None = None
    role: str | None = None
    statut_compte: str | None = None

    """"Ce fichier ne touche pas à MySQL et ne gère pas HTTP.

Il définit la forme d'un objet membre en sortie : si id_membre est un int ou si un champ est None, Pydantic le vérifie et le filtre.

S'il y a un SELECT * dans la base qui renvoie une colonne sensible en trop, ce schéma agit comme un filtre de sortie."""
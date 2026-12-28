"""Schémas Pydantic pour les membres (validation des entrées d'inscription et réponses JSON)."""
from pydantic import BaseModel, ConfigDict, EmailStr, Field
from typing import Literal

class MembreCompteOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id_membre: int
    nom: str
    prenom: str
    email: str | None = None
    role: str | None = None
    statut_compte: str | None = None


class MembreDetailOut(MembreCompteOut):
    pass 

class MembreCreate(BaseModel):
    nom: str = Field(min_length=2, max_length=100)
    prenom: str = Field(min_length=2, max_length=100)
    email: EmailStr
    annee_etude: str = Field(min_length=2, max_length=50)
    instance: Literal["Pilotage", "Bureau", "Membre"]
    role_titre: str = Field(min_length=2, max_length=100)
    login: str = Field(min_length=3, max_length=100)
    mot_de_passe: str = Field(min_length=8)



























""""Ce fichier ne touche pas à MySQL et ne gère pas HTTP.

Il définit la forme d'un objet membre en sortie : si id_membre est un int ou si un champ est None, Pydantic le vérifie et le filtre.

S'il y a un SELECT * dans la base qui renvoie une colonne sensible en trop, ce schéma agit comme un filtre de sortie."""
from sqlalchemy import Column, BigInteger, String, TIMESTAMP, Index, text

from app.db import Base


class User(Base):
    """SQLAlchemy model backing the credit_auth_db.users table.

    Used by the /auth/* routes for both customers and managers.
    """

    __tablename__ = "users"

    id = Column(BigInteger, primary_key=True, autoincrement=True)

    public_user_id = Column(String(64), nullable=False, unique=True)
    name = Column(String(150), nullable=False)
    email = Column(String(255), nullable=False, unique=True)
    phone = Column(String(32), nullable=True)
    password_hash = Column(String(255), nullable=False)

    # "customer" or "manager"
    role = Column(String(32), nullable=False, server_default="customer")

    created_at = Column(
        TIMESTAMP,
        nullable=False,
        server_default=text("CURRENT_TIMESTAMP"),
    )
    updated_at = Column(
        TIMESTAMP,
        nullable=False,
        server_default=text("CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP"),
    )

    __table_args__ = (
        Index("idx_users_role", "role"),
    )

    def __repr__(self) -> str:
        return f"<User id={self.id} email={self.email!r} role={self.role!r}>"

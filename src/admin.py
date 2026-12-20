"""Admin yetkisi verir veya geri alır.

python -m src.admin e-posta@adresi
python -m src.admin e-posta@adresi --kaldir
"""

import argparse

from src import api


def set_admin(email, allowed=True):
    """Hesap yoksa False döner."""
    con = api.db()
    try:
        with con:
            row = con.execute(
                "SELECT id FROM users WHERE email = ?", (email.strip().lower(),)
            ).fetchone()
            if row is None:
                return False
            if allowed:
                con.execute("INSERT OR IGNORE INTO admins VALUES (?)", row)
            else:
                con.execute("DELETE FROM admins WHERE user_id = ?", row)
        return True
    finally:
        con.close()


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("email")
    parser.add_argument("--kaldir", action="store_true", help="yetkiyi geri al")
    args = parser.parse_args()
    if not set_admin(args.email, not args.kaldir):
        raise SystemExit("Bu e-postayla kayıtlı hesap yok.")
    print("Yetki kaldırıldı." if args.kaldir else "Hesap artık admin.")

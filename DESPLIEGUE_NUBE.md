# Despliegue en la Nube (para dueños que solo usan teléfono)

Si el dueño del restaurante **no tiene computadora ni portátil** (solo teléfono celular), el sistema **no puede ejecutarse 24/7 dentro de un teléfono** porque Android/iOS cierran los procesos en segundo plano y la IP cambia constantemente.

La solución definitiva es subir el proyecto **una sola vez** a la nube (usando el `Dockerfile` ya incluido en este repositorio). Así:
- Corre **24/7 como software automático** sin tener que encender ninguna PC ni ejecutar comandos.
- Obtiene una dirección **`https://...`** real, con lo que **Android Chrome permite instalar "Asados Admin" como aplicación nativa (PWA)** con un toque.
- Los clientes escanean el QR o abren el enlace `/menu` desde **cualquier red (datos móviles 4G/5G o WiFi)** y ven la carta en su navegador sin instalar nada.

---

## Opción recomendada: Railway (GitHub + MySQL + Docker)

1. Sube este repositorio a GitHub.
2. Crea una cuenta en [Railway](https://railway.app/) (funciona incluso desde el navegador del teléfono).
3. Crea un **New Project → Deploy from GitHub Repo** y selecciona este repositorio (detectará automáticamente el `Dockerfile`).
4. En el mismo proyecto haz clic en **+ New → Database → MySQL**.
5. En el servicio de la app (`Variables`), configura estas variables de entorno:

| Variable | Valor |
|---|---|
| `DB_URL` | `jdbc:mysql://${{MySQL.MYSQLHOST}}:${{MySQL.MYSQLPORT}}/${{MySQL.MYSQLDATABASE}}?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=America/Bogota` |
| `DB_USERNAME` | `${{MySQL.MYSQLUSER}}` |
| `DB_PASSWORD` | `${{MySQL.MYSQLPASSWORD}}` |
| `DB_DRIVER` | `com.mysql.cj.jdbc.Driver` |
| `SQL_INIT_MODE` | `always` |
| `MENU_ADMIN_USERNAME` | `jonatan` (o el usuario del dueño) |
| `MENU_ADMIN_PASSWORD` | Una contraseña segura para el dueño |
| `RESTAURANTE_WHATSAPP` | Número de WhatsApp del restaurante con código de país (ej. `573001234567`) |
| `IMPRESORA_HABILITADA` | `false` |

6. En **Settings → Networking → Generate Domain** genera la URL pública `https://...up.railway.app`.
7. *(Opcional)* Para que las fotos subidas desde el celular no se pierdan al actualizar, añade un **Volume** montado en `/app/uploads` y define `MENU_UPLOADS_DIR=/app/uploads`.

---

## Uso diario desde el teléfono (sin computadora)

1. **Dueño / Administrador:**
   - Abre `https://tu-restaurante.../login` en Chrome (Android) o Safari (iPhone).
   - Toca **"Instalar app en este celular"** (o menú del navegador → *Instalar aplicación* / *Agregar a inicio*).
   - Desde la app instalada gestiona pedidos en tiempo real, productos, precios, usuarios y genera los códigos QR en **Mesas (QR)**.
2. **Clientes:**
   - Escanean el QR de la mesa o abren `https://tu-restaurante.../menu`.
   - Entran directo a la página web, arman su carrito y envían su pedido al panel del dueño y por WhatsApp.

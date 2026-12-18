# 🍖 ASADOS AL CARBÓN - Sistema de Menú y Pedidos

## ¿Qué incluye este proyecto?

- **Menú digital público** para los clientes (categorías, productos, precios, adicionales)
- **Gestión de pedidos** con impresión térmica automática (ticket de cocina)
- **Panel administrativo** para cambiar estados de pedidos (Recibido → En preparación → Listo → Entregado)
- **Reportes de ventas**
- **Acceso desde celular** (mismo WiFi, interfaz adaptable a pantallas pequeñas)
- **PWA - Aplicación instalable para el administrador** (se instala desde el navegador como app nativa)


---

## 🚀 INSTALACIÓN RÁPIDA (solo la primera vez)

### Paso 1: Instalar XAMPP (si no lo tienes)
1. Descarga XAMPP desde: https://www.apachefriends.org/
2. Instálalo en `C:\xampp` (ruta por defecto)
3. Asegúrate de que incluya **MariaDB** y **Apache**

### Paso 2: Instalar Java 17 (si no lo tienes)
Descarga e instala Java 17 desde: https://adoptium.net/

### Paso 3: Descomprimir este proyecto
Descomprime la carpeta del proyecto en cualquier lugar, por ejemplo:
`C:\Users\TuUsuario\Downloads\menu\`

---

## ▶️ CÓMO EJECUTAR EL SISTEMA (cada vez que quieras usarlo)

### Opción A: Un solo clic (Recomendado)
Haz doble clic en el archivo:
```
INICIAR-SISTEMA.bat
```
Esto hará automáticamente:
1. ✅ Iniciar MariaDB (base de datos)
2. ✅ Crear la base de datos `menu_digital` si no existe
3. ✅ Crear las tablas si no existen
4. ✅ Iniciar el servidor en el puerto 8085

### Opción B: Manual (si no funciona el .bat)
1. Abre XAMPP Control Panel y activa **MySQL/MariaDB**
2. Abre una terminal en la carpeta del proyecto
3. Ejecuta: `.\gradlew.bat bootRun`

---

## 📱 CÓMO USAR DESDE EL CELULAR

1. Conecta el celular al **mismo WiFi** que la computadora
2. Encuentra la IP de tu computadora (en la terminal: `ipconfig`)
3. Abre en el navegador del celular: `http://<TU_IP>:8085`
   - Ejemplo: `http://192.168.1.105:8085`

### Accesos rápidos desde el celular:
| Sección | URL |
|---------|-----|
| Menú público | `http://<IP>:8085/menu` |
| Panel admin | `http://<IP>:8085/login` |
| Pedidos en vivo | `http://<IP>:8085/admin/pedidos` |

**Credenciales del panel:**
- Usuario: `jonatan`
- Contraseña: `jonatan123`

---

## 🖨️ IMPRESORA TÉRMICA

Cada vez que un cliente hace un pedido, se imprime automáticamente un ticket en cocina.

- **Modo desarrollo (por defecto):** Los tickets se guardan como archivos `.txt` en la carpeta `tickets/` del proyecto
- **Modo impresora real:** Edita `src/main/resources/application.properties` y cambia:
  ```
  impresora.termica.host=192.168.1.XXX   # IP de tu impresora térmica
  impresora.termica.puerto=9100
  ```

---

## 🔄 INICIO AUTOMÁTICO CON WINDOWS

Para que el sistema arranque solo al encender la computadora:

1. Haz doble clic en:
   ```
   CONFIGURAR-INICIO-AUTOMATICO.bat
   ```
2. Esto copiará el script de inicio a la carpeta de inicio de Windows
3. Cada vez que enciendas la PC, el sistema se iniciará solo

---

## 🛑 CÓMO DETENER O ACTUALIZAR EL SOFTWARE

- Para **detener** el servidor en segundo plano, haz doble clic en **`DETENER-SISTEMA.bat`**.
- Si modificas el código o `application.properties`, ejecuta **`ACTUALIZAR-SOFTWARE.bat`** para recompilar `build\libs\asados-al-carbon.jar` y reiniciarlo.

---

## 📁 Estructura de archivos principales

```
menu/
├── INICIAR-SISTEMA.bat               # Arranca MariaDB y el software en segundo plano
├── DETENER-SISTEMA.bat               # Detiene el servidor del puerto 8085
├── ACTUALIZAR-SOFTWARE.bat           # Recompila asados-al-carbon.jar y reinicia
├── CONFIGURAR-INICIO-AUTOMATICO.bat  # Arranque automático al encender Windows + acceso directo
├── INSTALAR_MOVIL.md                 # Guía para app móvil Admin y acceso QR clientes
├── LEERME-PRIMERO.md                 # Este archivo
├── build/libs/asados-al-carbon.jar   # Software ejecutable empaquetado
├── logs/sistema.log                  # Registro de ejecución en segundo plano
└── tickets/                          # Tickets de impresión (se crea automáticamente)
```

---

## ❓ Solución de problemas

| Problema | Solución |
|----------|----------|
| El servidor no inicia | Verifica que Java 17 esté instalado y que MariaDB esté activo en XAMPP |
| El celular no conecta | Ambos dispositivos deben estar en el mismo WiFi. Revisa el firewall de Windows (puerto 8085) |
| Error de base de datos | Ejecuta `INICIAR-SISTEMA.bat` como administrador |
| No se imprimen tickets | Revisa la carpeta `tickets/` o configura la IP de la impresora real en `application.properties` |

---

## 📱 PWA - APLICACIÓN MÓVIL PARA EL ADMINISTRADOR

El sistema incluye una **PWA (Progressive Web App)** que permite al administrador "instalar" el panel en su teléfono como si fuera una aplicación nativa, sin necesidad de tiendas de aplicaciones (Google Play / App Store).

### Para el administrador (app instalable)

1. Ejecuta el servidor: `INICIAR-SISTEMA.bat`
2. En el navegador del celular (Chrome en Android o Safari en iPhone), entra a:
   `http://<TU_IP>:8085/login`
3. Inicia sesión con:
   - Usuario: `jonatan`
   - Contraseña: `jonatan123`
4. **Instalar la app:**
   - **Android (Chrome):** Toque los tres puntos (⋮) → **"Agregar a pantalla de inicio"**
   - **iPhone (Safari):** Toque el botón de compartir (📤) → **"En la pantalla de inicio"**
5. Ya tendrás el ícono "Asados Admin" en tu pantalla de inicio. Tócalo y se abrirá el panel en pantalla completa, como una app real.

### Para los clientes (navegador, sin instalar nada)

Los clientes **no necesitan instalar nada**. Solo deben:

1. Conectarse al mismo WiFi que la computadora
2. Abrir el navegador y entrar a:
   `http://<TU_IP>:8085/menu`
3. O escanear un código QR que contenga esa URL (puedes generar uno gratis en cualquier página web de QR codes)

Desde ahí pueden ver el menú, hacer pedidos y pagar/enviar por WhatsApp.

---

## 📱 Resumen de acceso desde el celular

| Quién | Qué hace | URL |
|-------|----------|-----|
| **Administrador** | Instala la PWA como app | `http://<IP>:8085/login` |
| **Cliente** | Entra desde navegador (sin instalar) | `http://<IP>:8085/menu` |

---


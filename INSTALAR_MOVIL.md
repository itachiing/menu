# 📱 Instalación y uso desde dispositivo móvil (celular)

Esta guía explica cómo instalar y usar el sistema "Asados al Carbón" desde un teléfono celular, ya sea para ver el menú público o administrar pedidos desde el panel.

---

## Requisitos previos

1. **Computadora con el servidor ejecutando** (Windows con XAMPP/MariaDB y Java 17)
2. **Celular y computadora conectados a la misma red WiFi**
3. **Java 17 instalado** en la computadora

---

## Paso 1: Encontrar la IP local de la computadora

En la computadora donde corre el servidor, abra una terminal (PowerShell o CMD) y ejecute:

```powershell
ipconfig
```

Busque la línea **"Dirección IPv4"** bajo su adaptador WiFi. Ejemplo:

```
Adaptador de LAN inalámbrica Wi-Fi:
   Dirección IPv4: 192.168.1.105
```

Anote esa IP (en el ejemplo es `192.168.1.105`).

---

## Paso 2: Iniciar el software en la computadora

Haz doble clic en **`INICIAR-SISTEMA.bat`** (o configura **`CONFIGURAR-INICIO-AUTOMATICO.bat`** para que arranque solo al encender Windows, sin tener que ejecutar comandos).

El software quedará corriendo en segundo plano en:
- **Computadora:** http://localhost:8085
- **Celular:** http://<TU_IP>:8085 (ejemplo: http://192.168.1.105:8085)

> El proyecto está configurado con `server.address=0.0.0.0` para aceptar conexiones desde cualquier dispositivo en la red local. Si un celular no conecta, ejecuta `CONFIGURAR-INICIO-AUTOMATICO.bat` **como Administrador** para abrir el puerto `8085` en el Firewall de Windows.

---

## Paso 3: Conectar desde el celular

### Para clientes (escanean el QR o entran al enlace)
Los clientes **no instalan ninguna app**. Al escanear el código QR de la mesa o abrir el enlace:
1. Conectan el celular al **mismo WiFi** (o al enlace público si usas un túnel).
2. Se abre directo la página web del menú: `http://<TU_IP>:8085/menu` (o `/menu?mesa=1`).
3. Seleccionan sus platos y envían el pedido a cocina y WhatsApp.

### Para el administrador (App móvil instalable - PWA)
1. En el celular (Chrome en Android o Safari en iPhone), entra a:
   `http://<TU_IP>:8085/login`
2. Inicia sesión con:
   - **Usuario:** `jonatan`
   - **Contraseña:** `jonatan123`
3. **Instalar como aplicación en el celular:**
   - **Android (Chrome):** Si aparece el botón **"Instalar app en este celular"** (en el login o al final de la barra lateral del panel), tócalo. Si estás en red WiFi local sin HTTPS (`http://192.168...`), toca los tres puntos (**⋮**) → **"Agregar a pantalla de inicio"**. *(Nota: Chrome solo muestra la instalación automática WebAPK en orígenes `https://` o `localhost`; si usas `http://` local, el acceso directo en pantalla de inicio funciona igual de rápido).*
   - **iPhone (Safari):** Toca el botón de compartir (**📤**) → **"Agregar a inicio"**.
4. Tendrás el ícono **"Asados Admin"** en tu celular para abrir pedidos, platos, mesas QR y reportes en pantalla completa.

---

## Solución de problemas

| Problema | Solución |
|----------|----------|
| El celular no carga la página | Verifique que ambos dispositivos estén en el **mismo WiFi** |
| Página no responde | Revise que el servidor esté corriendo (`.\gradlew.bat bootRun`) |
| IP no funciona | Confirme la IP con `ipconfig` y que no haya firewall bloqueando el puerto 8085 |
| Error de base de datos | Inicie XAMPP y verifique que MariaDB esté activo |
| Pantalla muy pequeña | Gire el celular a modo horizontal o use la versión de escritorio del navegador |

---

## Notas importantes

- **La impresora térmica** imprime automáticamente cada pedido nuevo (configurado en modo archivo por defecto; cambie `impresora.termica.host` a la IP de la impresora para uso real).
- **El chatbot con Google Gemini fue removido** de esta versión del proyecto.
- Para dejar de usar el servidor, presione `Ctrl+C` en la terminal donde se ejecuta.

---

## URLs rápidas desde el celular

| Sección | URL |
|---------|-----|
| Menú público | `http://<IP>:8085/menu` |
| Login (panel admin) | `http://<IP>:8085/login` |
| Pedidos en vivo | `http://<IP>:8085/admin/pedidos` |
| Productos | `http://<IP>:8085/admin/productos` |
| Reportes | `http://<IP>:8085/admin/reportes` |

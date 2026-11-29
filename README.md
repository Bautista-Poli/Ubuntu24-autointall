# Autoinstall Ubuntu 24.04 Desktop (notebooks)

Instalación desatendida desde pendrive: usuario `allaria`, disco cifrado
(LVM + LUKS) y cliente de Landscape SaaS ya configurado. Todo se deja listo
durante la instalación, así que no hace falta red en el primer arranque:
el equipo queda como `nb-<número de serie>` y se registra solo en Landscape
apenas tenga conexión (cable o WiFi).

## Pasos

1. Copiar `.env.example` a `.env` y completarlo.
2. Generar el hash de la contraseña del usuario y pegarlo en `PASSWORD_HASH`:

   ```bash
   openssl passwd -6
   ```

3. Generar el archivo (funciona en Git Bash):

   ```bash
   ./build.sh
   ```

4. Grabar la ISO de Ubuntu 24.04.5.1 Desktop en el pendrive con Rufus, en **modo ISO**.
5. Copiar `build/autoinstall.yaml` a la raíz del pendrive.
6. Bootear la notebook desde el pendrive (en ASUS, con `Esc`) y elegir la
   instalación automatizada.
7. Después del primer arranque, cambiar la passphrase LUKS. La partición
   cifrada es la que `lsblk -f` muestra como `crypto_LUKS`:

   ```bash
   sudo cryptsetup luksChangeKey /dev/nvme0n1p3
   ```

8. El registro en Landscape ocurre solo, pero únicamente cuando la notebook
   tiene red: el servicio `landscape-enroll` corre `landscape-config --silent`
   con los valores de `/etc/landscape/client.conf` y, si falla (por ejemplo,
   sin conexión), reintenta cada 60 s indefinidamente. Una vez registrada ya no
   vuelve a correr. Para verificarlo:

   ```bash
   sudo landscape-config --is-registered; echo $?   # 0 = registrada
   systemctl status landscape-enroll
   ```

9. Cuando el equipo aparezca en Landscape, aceptarlo si hace falta y correr
   `pro attach` desde Landscape como script (usuario `root`):

   ```bash
   pro attach TOKEN_DE_UBUNTU_PRO
   ```

## Secretos

`.env`, `build/` y el pendrive contienen la passphrase LUKS y la clave de
registro de Landscape en texto plano. `.env` y `build/` no se commitean; el
pendrive hay que guardarlo o borrarlo después de usarlo.

En el equipo instalado, el servicio `limpiar-autoinstall` borra en el primer
arranque la copia del autoinstall que deja el instalador en
`/var/log/installer/autoinstall-user-data`. La clave de Landscape queda en
`/etc/landscape/client.conf` (permisos 640, `root:landscape`): legible solo
por root y por el grupo `landscape`, que necesita el cliente para leer la
configuración.

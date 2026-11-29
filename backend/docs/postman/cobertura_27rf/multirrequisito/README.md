# Demostración local en Postman Desktop

Desde la raíz del repositorio en PowerShell, con Docker Desktop activo, la imagen postgres:17 y las dependencias de desarrollo del backend instaladas en .venv, ejecuta:

```powershell
.\.venv\Scripts\python.exe backend/docs/postman/cobertura_27rf/multirrequisito/selector_local.py
```

Mantén la consola abierta. En Postman importa Nuclear-MULTI.postman_collection.json de esta carpeta y el entorno privado que el selector genera en %LOCALAPPDATA%\NuclearStandLocal\Nuclear-MULTI.postman_environment.json. Selecciona **Nuclear - todas las carpetas (local)**.

1. Abre **Nuclear - probar cualquier requisito** y elige la carpeta que corresponda.
2. Empieza con la solicitud 01 y pulsa **Send**. La primera petición prepara los datos en PostgreSQL local.
3. Abre **Test Results** y continúa en orden. Al cambiar de carpeta, comienza otra vez desde su primera solicitud.

El selector escucha en 127.0.0.1:18647. Cada requisito usa datos sintéticos y el flujo de correo usa un receptor SMTP local. Conserva el archivo del entorno solo en tu equipo.

El archivo verificaciones.csv recoge las aserciones de las ejecuciones locales aprobadas por carpeta, incluidos los reintentos tras las correcciones. Para regenerar la colección unificada tras cambiar la maestra, ejecuta generar.py.

## Inicio y diagnostico en Windows

Desde la raiz, con .venv y postgres:17 preparados, abra Encender-Postman-local.cmd.
Deja una consola independiente y utiliza selector_local.py sin Docker Compose ni VPS.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\postman-local.ps1 -Accion Comprobar
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\postman-local.ps1 -Accion Entorno
```

Entorno imprime ruta, nombre y nombres de variables, sin sus valores. Iniciar
comprueba Python >=3.12, dependencias, Docker e imagen PostgreSQL 17. Si el puerto
18647 esta ocupado, conserva el servicio existente y no crea otra instancia.
No instala dependencias automaticamente. Puede usar -Repositorio con otra copia.

Si la coleccion ya existe, importe solo el entorno y seleccione Nuclear - todas
las carpetas (local) arriba. La clave inicial autoriza al selector; el primer
paso de cada carpeta obtiene las demas variables. Empiece por 01 y siga en orden.
Un 401/403 puede aprobar una prueba negativa: revise sus aserciones originales.

Para detener, pulse Ctrl+C en la consola del selector y espere su limpieza.
No detenga contenedores ajenos ni cierre Docker para limpiar. Para repetir un RF
con una base nueva, reinicie el selector o cambie primero a otra carpeta:
repetir 01 del mismo RF conserva el laboratorio activo. El entorno privado
permanece para la proxima sesion; no lo comparta ni publique.

# ejercicio1_registro

Aplicación Symfony 7.4 con un formulario de registro de usuarios que muestra los datos enviados.

Autor: Sergio Ruiz Ortiz · 2º DAW

## Despliegue con Docker

La aplicación se despliega con tres contenedores orquestados con `docker compose`:

| Servicio | Contenedor | Qué hace |
|---|---|---|
| `db` | `symfony-db` | Base de datos MariaDB 11.4 con healthcheck |
| `symfony-app` | `symfony-app` | La aplicación Symfony con PHP-FPM. Aplica las migraciones al arrancar |
| `proxy` | `symfony-proxy` | Nginx: redirige HTTP a HTTPS, genera el certificado y sirve los ficheros estáticos |

### Requisitos

- Docker Desktop, o Docker Engine con el plugin `docker compose`.
- Los puertos **80** y **443** libres en tu equipo (para Apache, XAMPP o Nginx si los tienes arrancados).
- Git, para clonar el repositorio.

### 1. Clonar el proyecto

```bash
git clone https://github.com/SergioRuiz07/ejercicio1_registro.git
cd ejercicio1_registro
git switch tech-dockerizacion
```

### 2. Crear el fichero `.env.docker`

Las contraseñas no están en el repositorio. Hay que crear el fichero a partir de la plantilla:

```bash
cp .env.docker.dist .env.docker
```

Después abre `.env.docker` y cambia:

- `MARIADB_PASSWORD` y `MARIADB_ROOT_PASSWORD`: pon tus propias contraseñas (solo letras y números).
- `APP_SECRET`: genera uno con `php -r "echo bin2hex(random_bytes(16)), PHP_EOL;"`.
- `DATABASE_URL`: pon la misma contraseña que en `MARIADB_PASSWORD`. El host tiene que ser `db`, nunca `localhost`.

> `.env.docker` está en el `.gitignore`: **no se sube nunca a Git**.

### 3. Arrancar

```bash
docker compose up -d --build
```

Comprueba que los tres contenedores están arrancados y que `symfony-db` aparece como `healthy`:

```bash
docker compose ps
```

### 4. Acceder

Abre **https://localhost/registro** en el navegador.

El certificado es autofirmado, así que el navegador avisará de que no es de confianza. Acepta la excepción para continuar. Si entras por `http://localhost` te redirige automáticamente a HTTPS.

### 5. Parar

```bash
# Para los contenedores y conserva los datos (BD, uploads y certificado)
docker compose down

# Para los contenedores y BORRA los volúmenes (¡se pierden la BD y los uploads!)
docker compose down -v
```

### Comandos útiles

```bash
# Ver los logs de cada servicio
docker compose logs -f symfony-app
docker compose logs -f proxy
docker compose logs -f db

# Ejecutar comandos de Symfony dentro del contenedor
docker compose exec symfony-app php bin/console doctrine:migrations:status
docker compose exec symfony-app php bin/console debug:router
```

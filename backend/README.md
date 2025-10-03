# Backend Informativo de SQL

Este backend es una aplicación en Ruby que utiliza Sinatra para proporcionar una API informativa sobre el contenido de este repositorio de aprendizaje de SQL. Permite listar los archivos de script, ver su contenido y consultar una base de datos SQLite generada a partir de dichos scripts.

---

## 🚀 **Cómo Empezar**

### **Requisitos Previos**

-   **Ruby**: Asegúrate de tener Ruby instalado. Puedes verificarlo con `ruby -v`.
-   **Bundler**: Es el gestor de paquetes de Ruby. Si no lo tienes, instálalo con `gem install bundler`.

### **1. Instalación de Dependencias**

1.  **Navega al Directorio del Backend**:
    ```bash
    cd backend
    ```

2.  **Instala las Gemas (Dependencias)**:
    Bundler instalará las gemas necesarias (Sinatra, SQLite3, etc.) en un directorio local (`vendor/bundle`) para evitar conflictos con el sistema.

    ```bash
    bundle install --path vendor/bundle
    ```

### **2. Creación de la Base de Datos**

El repositorio contiene scripts SQL (`.sql`, `.txt`) que se utilizarán para crear y poblar una base de datos SQLite.

1.  **Ejecuta el Script de Configuración**:
    Este comando leerá todos los archivos SQL, creará `database.db` y ejecutará las sentencias SQL que encuentre.

    ```bash
    bundle exec ruby db_setup.rb
    ```

    > **Nota**: El script puede reportar errores si encuentra SQL inválido o sentencias incompletas en los archivos, lo cual es normal dado que el repositorio contiene notas y borradores.

### **3. Ejecución del Servidor**

Una vez que la base de datos esté creada, puedes iniciar el servidor de la API.

1.  **Inicia el Servidor con Rackup**:
    La forma estándar de iniciar una aplicación de Sinatra es con el comando `rackup`.

    ```bash
    bundle exec rackup
    ```

2.  **Accede a la Aplicación**:
    El servidor se ejecutará en `http://localhost:9292` por defecto. Puedes acceder a la API a través de los endpoints documentados a continuación.

> ⚠️ **Solución de Problemas de Entorno**
> Durante el desarrollo, se encontraron problemas con el entorno de ejecución que pueden impedir que `bundle exec` funcione correctamente. Si encuentras un error de "command not found", asegúrate de que el `PATH` de tu shell incluya el directorio de ejecutables de las gemas.

---

## 📖 **Endpoints de la API**

-   **`GET /`**
    -   Muestra un mensaje de bienvenida confirmando que el servidor está en funcionamiento.

-   **`GET /api/files`**
    -   **Descripción**: Devuelve una lista de todos los archivos `.sql` y `.txt` disponibles en el repositorio.
    -   **Respuesta**: `{"files": ["archivo1.sql", "archivo2.txt", ... ]}`

-   **`GET /api/files/:filename`**
    -   **Descripción**: Muestra el contenido de un archivo específico.
    -   **Respuesta**: `{"filename": "nombre_del_archivo", "content": "contenido_del_archivo"}`

-   **`GET /api/tables`**
    -   **Descripción**: Devuelve una lista de todas las tablas en la base de datos `database.db`.
    -   **Respuesta**: `{"tables": ["tabla1", "tabla2", ... ]}`

-   **`GET /api/tables/:table_name`**
    -   **Descripción**: Devuelve todos los registros de una tabla específica.
    -   **Respuesta**: `{"table": "nombre_de_la_tabla", "columns": [...], "rows": [...]}`
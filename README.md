# AgroSim

AgroSim es una aplicación de simulación agrícola basada en modelos matemáticos y ecuaciones diferenciales para el estudio y control de plagas agrícolas (como el gusano cogollero, pulgón, mosca blanca, barrenador y trips) en diversos cultivos.

## Estructura del Proyecto

El proyecto está organizado de la siguiente manera para mantener un código limpio y fácil de entender:

```text
AgroSim/
├── backend/            # Servidor Flask (Python)
│   ├── motor.py        # Motor principal de simulación y API Flask
│   └── requirements.txt# Dependencias de Python
├── frontend/           # Interfaz de usuario (Flutter Web)
│   ├── lib/            # Código fuente de Flutter
│   ├── web/            # Archivos de la web app de Flutter
│   └── pubspec.yaml    # Dependencias de Flutter
├── docs/               # Documentación y reportes del proyecto
│   ├── explicacion_sencilla_agrosim.docx
│   └── reporte_tecnico_agrosim.docx
├── .gitignore          # Archivo para ignorar temporales y compilados en git
└── README.md           # Este archivo de instrucciones
```

---

## Cómo Ejecutar el Proyecto

### 1. Requisitos Previos

Asegúrate de tener instalado:
* **Python 3.x**
* **Flutter SDK** (para desarrollo/modificación del frontend)

---

### 2. Ejecutar el Servidor Backend (Flask)

El backend de Python expone los servicios de simulación matemática.

1. Ve a la carpeta `backend`:
   ```bash
   cd backend
   ```
2. Instala las dependencias necesarias:
   ```bash
   pip install -r requirements.txt
   ```
3. Inicia el servidor de simulación:
   ```bash
   python motor.py
   ```
4. El servidor se iniciará en `http://127.0.0.1:5000` y abrirá automáticamente tu navegador web por defecto para interactuar con la interfaz de AgroSim.

---

### 3. Ejecutar y Compilar el Frontend (Flutter)

Si deseas modificar la interfaz o levantar el frontend de forma independiente:

1. Ve a la carpeta `frontend`:
   ```bash
   cd frontend
   ```
2. Obtén los paquetes de Flutter:
   ```bash
   flutter pub get
   ```
3. Ejecuta la aplicación de Flutter en modo desarrollo:
   ```bash
   flutter run -d chrome
   ```
4. Para compilar la interfaz de producción que utiliza `motor.py`:
   ```bash
   flutter build web
   ```
   La compilación resultante en `frontend/build/web` será servida directamente por el servidor Flask al ejecutar `python backend/motor.py`.

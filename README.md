StorageCraft - Sistema de Gestión de Almacenamiento y Logística

Plataforma web diseñada para el monitoreo, organización y control en tiempo real de inventarios masivos y redes de almacenamiento inspiradas en entornos técnicos de Minecraft. El sistema integra una interfaz web responsiva con una base de datos relacional estructurada (BD_StorageCraft_V2.sql) para gestionar almacenes, cofres, jugadores, transacciones y automatización.

Funcionalidades Principales

• Monitoreo de Inventarios: Control centralizado de ítems, capacidades de almacenamiento y distribución de recursos entre múltiples cofres y almacenes.
• Trazabilidad Topológica y Redstone: Registro y seguimiento de redes de transporte automatizado y nodos de almacenamiento.
• Gestión de Operaciones y Jugadores: Historial de transacciones, adición y retiro de materiales mediante procedimientos almacenados en base de datos.
• Interfaz Web Responsiva: Panel de control desarrollado con HTML5, CSS3 y Bootstrap 5 para una navegación intuitiva desde escritorio o dispositivos móviles.

Arquitectura y Base de Datos

• Script SQL (BD_StorageCraft_V2.sql): Incluye la definición completa de tablas relacionales (almacenes, cofres, inventarios, ítems, jugadores, redes redstone y movimientos) junto con procedimientos almacenados para validar límites de capacidad y consistencia de datos.
• Backend / Persistencia: Estructura configurada en Java / Spring Boot con soporte para bases de datos MySQL en la nube.
• Frontend: HTML5, CSS3, Bootstrap 5 y JavaScript.

Cómo ejecutar el proyecto

1. Importar la base de datos: Abre MySQL Workbench o phpMyAdmin y ejecuta el archivo BD_StorageCraft_V2.sql incluido en la raíz de este repositorio para crear las tablas y procedimientos almacenados.
2. Clonar el repositorio: Ejecuta git clone https://github.com/carlosmato27/StorageCraft.git en tu terminal.
3. Configuración: Si vas a levantar el módulo backend, actualiza las credenciales de tu base de datos en el archivo application.properties y ejecuta la aplicación en tu IDE favorito.

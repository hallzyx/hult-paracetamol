# Medicamentos Genéricos - Flutter App

Aplicación móvil para facilitar el acceso a medicamentos genéricos en Perú, desenvolviendo confianza y optimizando acceso a través de OCR, validación de bioequivalencia y verificación de stock en tiempo real.

## 📋 Documentación del Proyecto

- **[context.md](context.md)** - Contexto del problema, crisis de medicamentos, marco regulatorio
- **[features.md](features.md)** - 10 features principales del producto
- **[insights.md](insights.md)** - Preguntas y respuestas del especialista médico
- **[userflows.md](userflows.md)** - 3 user flows core con diagramas Mermaid y especificaciones UX
- **[ux-analysis.md](ux-analysis.md)** - Análisis UX/UI basado en mejores prácticas

## 🚀 Primeros Pasos

### Requisitos Previos

- Flutter SDK (>= 3.0)
- Dart (incluido en Flutter)
- Git

### Instalación

```bash
# Obtener dependencias
flutter pub get
```

## 🎯 Ejecutar la Aplicación

### En Chrome (Web) - RECOMENDADO PARA DESARROLLO

```bash
flutter run -d chrome
```

La aplicación se abrirá automáticamente en `http://localhost:52000`

### En Windows (Desktop)

```bash
flutter run -d windows
```

### En Android/iOS

```bash
flutter run
```

## 📱 Plataformas Soportadas

- ✅ **Web** (Chrome, Edge, Firefox)
- ✅ **Windows** (Desktop)
- ✅ **Android**
- ✅ **iOS**

## 🎨 Design System (Implementado)

### Colores

```
Primary: #0066CC (Azul médico - confianza)
Success: #00AA66 (Verde - bioequivalencia)
Warning: #FFB800 (Amarillo - precaución)
Error: #DC3545 (Rojo - problemas)
```

### Componentes Clave

- **Semáforo de Bioequivalencia**: 3 estados (Verde/Amarillo/Rojo)
- **Card de Farmacia**: Compacto con quick actions
- **Loading State**: Skeleton + progress bar

## ♿ Accesibilidad (WCAG AA)

- ✅ Contraste 4.5:1
- ✅ Touch targets 44x44px (48x48px móvil)
- ✅ Soporte para screen readers
- ✅ Navegación por teclado
- ✅ Multilingüe: Español, Quechua, Aymara

---

**Última actualización**: 28 de enero de 2026  
**Estado del Proyecto**: En desarrollo  
**Versión Actual**: 0.1.0
# hult-paracetamol

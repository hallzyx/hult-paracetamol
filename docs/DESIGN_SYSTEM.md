# Design System - Aplicación de Medicina

## Paleta de Colores

Esta guía establece los colores oficiales para la aplicación de medicina, diseñados para transmitir confianza, profesionalismo y seguridad en el sector salud.

---

## 🎨 Colores Principales

### Azul Médico (Primary)
El color principal representa confianza, profesionalismo y el sector de la salud.

| Color | Valor | Uso |
|-------|-------|-----|
| Primary | `#0077B6` | Botones principales, iconos de navegación, headers |
| Primary Light | `#E3F2FD` | Fondos de tarjetas, highlight de selección |
| Primary Lighter | `#BBDEFB` | Estados hover, bordes sutiles |
| Primary Dark | `#005A8C` | текст sobre fondos claros, énfasis |
| Primary Darker | `#003D5C` | Sombras, estados activos |

---

## 🟢 Verde Salud (Secondary)
Representa bioequivalencia, aprobación y bienestar.

| Color | Valor | Uso |
|-------|-------|-----|
| Secondary | `#2E7D32` | Estados exitosos, confirmaciones |
| Secondary Light | `#E8F5E9` | Badges de éxito, fondos de confirmación |
| Secondary Dark | `#1B5E20` | Texto sobre fondos claros |

---

## 🟠 Coral Médico (Accent)
Para llamadas a acción importantes y alertas.

| Color | Valor | Uso |
|-------|-------|-----|
| Accent | `#FF7043` | Notificaciones, alertas importantes |
| Accent Light | `#FBE9E7` | Fondos de alertas |

---

## 🚦 Colores de Estado (Semáforo Médico)

### Verde: Aprobado/Bioequivalente
| Color | Valor | Uso |
|-------|-------|-----|
| Status Approved | `#4CAF50` | Indicador de bioequivalencia |
| Status Approved Light | `#E8F5E9` | Fondo del indicador |

### Amarillo: Pendiente/Precaución
| Color | Valor | Uso |
|-------|-------|-----|
| Status Pending | `#FFC107` | Indicador de pendiente |
| Status Pending Light | `#FFF8E1` | Fondo del indicador |

### Rojo: Crítico/No Disponible
| Color | Valor | Uso |
|-------|-------|-----|
| Status Critical | `#E53935` | Errores, contraindicaciones |
| Status Critical Light | `#FFEBEE` | Fondo de errores |

### Azul: Información
| Color | Valor | Uso |
|-------|-------|-----|
| Status Info | `#2196F3` | Información, referencias |
| Status Info Light | `#E3F2FD` | Fondo de información |

---

## 💊 Colores de Medicamentos

### Por Tipo
| Tipo | Color | Valor |
|------|-------|-------|
| Genérico | Azul | `#0077B6` |
| De Marca | Púrpura | `#7B1FA2` |
| Controlado | Rojo | `#D32F2F` |
| Venta Libre (OTC) | Verde | `#388E3C` |

### Por Forma Farmacéutica
| Forma | Color | Valor |
|-------|-------|-------|
| Tableta | Indigo | `#5C6BC0` |
| Cápsula | Teal | `#26A69A` |
| Jarabe | Rosa | `#EC407A` |
| Inyección | Azul | `#42A5F5` |
| Crema | Amarillo | `#FFCA28` |

---

## 📝 Colores de Texto

| Nivel | Color | Valor | Uso |
|-------|-------|-------|-----|
| Primary | Negro suave | `#1A1A2E` | Títulos, texto principal |
| Secondary | Gris medio | `#4A4A68` | Subtítulos |
| Tertiary | Gris | `#6B6B8A` | Texto secundario |
| Muted | Gris claro | `#9E9EB3` | Placeholders, hints |
| Disabled | Gris muy claro | `#C5C5D0` | Texto deshabilitado |

---

## 🃏 Badges y Etiquetas

### Badge de Éxito
- Fondo: `#E8F5E9`
- Texto: `#2E7D32`

### Badge de Advertencia
- Fondo: `#FFF8E1`
- Texto: `#F57F17`

### Badge de Error
- Fondo: `#FFEBEE`
- Texto: `#C62828`

### Badge de Información
- Fondo: `#E3F2FD`
- Texto: `#1565C0`

---

## 📱 Colores de Cobertura de Seguro

| Estado | Color | Valor |
|--------|-------|-------|
| Cobertura Total | Verde | `#4CAF50` |
| Cobertura Parcial | Amarillo | `#FFC107` |
| Sin Cobertura | Rojo | `#E53935` |
| Pendiente | Gris | `#9E9E9E` |

---

## 🎯 Estados de Reserva

| Estado | Color | Valor |
|--------|-------|-----|
| Pendiente | Amarillo | `#FFC107` |
| Confirmado | Verde | `#4CAF50` |
| Listo para Recoger | Azul | `#2196F3` |
| Cancelado | Rojo | `#E53935` |

---

## 📐 Gradientes

### Primary Gradient
```dart
LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF0077B6), Color(0xFF005A8C)],
)
```

### Success Gradient
```dart
LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
)
```

### Medical Cross Gradient
```dart
LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF0077B6), Color(0xFF00B4D8)],
)
```

---

## 💡 Guía de Uso

### Cuándo usar cada color

1. **Primary (Azul)**: Elementos principales de navegación, botones de acción primaria, iconos de la app.

2. **Secondary (Verde)**: Confirmaciones, estados exitosos, elementos aprobados.

3. **Accent (Coral)**: Alertas importantes, notificaciones que requieren atención.

4. **Status Colors**: Usar según el estado del elemento (aprobado/pendiente/crítico).

5. **Med Colors**: Para distinguir tipos de medicamentos en búsquedas y listas.

### Accesibilidad

- Todos los colores de texto deben tener contraste mínimo de 4.5:1 con su fondo.
- No usar solo color para transmitir información (usar iconos + color).
- Los estados de error siempre deben tener un indicador adicional (icono o texto).

---

## 🔧 Uso en Código

```dart
import 'package:flutter/material.dart';
import 'package:tu_app/core/constants/colors.dart';

// Botón primario
Container(
  decoration: BoxDecoration(
    color: AppColors.primary,
    borderRadius: BorderRadius.circular(12),
  ),
  child: Text('Buscar Medicamentos', 
    style: TextStyle(color: AppColors.textOnPrimary),
  ),
);

// Badge de éxito
Container(
  color: AppColors.badgeSuccess,
  child: Text('Bioequivalente', 
    style: TextStyle(color: AppColors.badgeSuccessText),
  ),
);

// Indicador de estado
Container(
  color: AppColors.statusApprovedLight,
  child: Icon(Icons.check_circle, color: AppColors.statusApproved),
);
```

---

## 📋 Archivos del Design System

- [`lib/core/constants/colors.dart`](lib/core/constants/colors.dart) - Definición de colores
- [`lib/core/theme/app_theme.dart`](lib/core/theme/app_theme.dart) - Tema de la aplicación
- `lib/shared/widgets/` - Componentes reutilizables

/// Strings constantes de la aplicación
/// Facilita internacionalización futura (quechua, aymara)
class AppStrings {
  AppStrings._();

  // App
  static const String appName = 'Genéricos Perú';
  static const String appTagline =
      'Medicamentos seguros, decisiones inteligentes';

  // Home
  static const String homeTitle = 'Buscar Medicamento';
  static const String homeScanButton = 'Escanear Receta';
  static const String homeManualButton = 'Buscar Manualmente';

  // Scan
  static const String scanTitle = 'Escanear Receta';
  static const String scanInstruction = 'Coloca tu receta dentro del recuadro';
  static const String scanTakePhoto = 'Tomar Foto';
  static const String scanProcessing = 'Analizando receta...';
  static const String scanIdentifying = 'Identificando medicamento...';
  static const String scanSearching = 'Buscando genéricos...';
  static const String scanError = 'No pudimos leer la receta';
  static const String scanRetry = 'Intentar de nuevo';
  static const String scanManual = 'Ingresar manualmente';

  // Results
  static const String resultsTitle = 'Resultado';
  static const String resultsDCI = 'Principio Activo (DCI)';
  static const String resultsBioequivalent = 'Bioequivalente certificado';
  static const String resultsNoCert = 'Sin certificación aún';
  static const String resultsNotGeneric = 'No es genérico';
  static const String resultsBrandPrice = 'Precio marca';
  static const String resultsGenericPrice = 'Precio genérico';
  static const String resultsSavings = 'Ahorras';
  static const String resultsViewCert = 'Ver certificación DIGEMID';
  static const String resultsChoose = 'Elegir este genérico';
  static const String resultsViewMore = 'Ver más opciones';

  // Bioequivalencia
  static const String bioGreenTitle = 'Bioequivalente certificado';
  static const String bioGreenDesc =
      'Estudios DIGEMID demuestran misma eficacia';
  static const String bioYellowTitle = 'Genérico legal';
  static const String bioYellowDesc = 'Sin estudios de bioequivalencia aún';
  static const String bioRedTitle = 'No es genérico';
  static const String bioRedDesc = 'No se recomienda como alternativa';

  // =============================================
  // User Flow 2: Cobertura y Farmacias
  // =============================================

  // Coverage Screen
  static const String coverageTitle = 'Verificar Cobertura';
  static const String coverageVerifying = 'Validando cobertura...';
  static const String coverageCovered = 'Cubierto por tu seguro';
  static const String coverageNotCovered = 'No cubierto por tu seguro';
  static const String coverageCopay = 'Tu copago';
  static const String coverageInsuranceCovers = 'Seguro cubre';
  static const String coverageSavingsVsBrand = 'Ahorras vs marca';
  static const String coverageAlternatives = 'Alternativas cubiertas:';
  static const String coveragePayFullPrice = 'Pagarás 100% de bolsillo';
  static const String coverageContinueWithout = 'Continuar sin cobertura';
  static const String coverageSearchPharmacies = 'Buscar farmacias con stock';

  // Insurance
  static const String insuranceTitle = 'Selecciona tu seguro';
  static const String insuranceSubtitle =
      'Esto nos permite calcular tu copago y verificar cobertura.';
  static const String insuranceNotConfigured = 'Sin seguro configurado';
  static const String insuranceConfigurePrompt =
      'Configura tu EPS/SIS para ver copago';
  static const String insuranceConfirm = 'Confirmar';
  static const String insuranceTypeSIS = 'SIS';
  static const String insuranceTypeSISDesc = 'Seguro Integral de Salud';
  static const String insuranceTypeEPS = 'EPS';
  static const String insuranceTypeEPSDesc = 'Entidad Prestadora de Salud';
  static const String insuranceTypeEsSalud = 'EsSalud';
  static const String insuranceTypeEsSaludDesc = 'Seguro Social de Salud';
  static const String insuranceTypeNone = 'Sin seguro';
  static const String insuranceTypeNoneDesc = 'Pago 100% de bolsillo';

  // Pharmacy List
  static const String pharmacyTitle = 'Farmacias con Stock';
  static const String pharmacySearching = 'Buscando farmacias cercanas...';
  static const String pharmacyExpanding = 'Expandiendo búsqueda...';
  static const String pharmacyFound = 'farmacias con stock';
  static const String pharmacyNoStock = 'Sin stock cercano';
  static const String pharmacyNoStockDesc =
      'No encontramos farmacias con stock en tu zona.';
  static const String pharmacyNotifyMe = 'Notificarme';
  static const String pharmacyViewDelivery = 'Ver delivery';
  static const String pharmacyVerified = 'Stock verificado';
  static const String pharmacyProbable = 'Stock probable';
  static const String pharmacyConfirm = 'Confirmar stock';
  static const String pharmacyReliability = 'confiabilidad';

  // Pharmacy Filters
  static const String filterPrice = 'Precio';
  static const String filterDistance = 'Distancia';
  static const String filterRating = 'Rating';

  // Quick Actions
  static const String actionCall = 'Llamar';
  static const String actionGPS = 'GPS';
  static const String actionReserve = 'Reservar';
  static const String actionDelivery = 'Delivery';
  static const String actionCallTo = 'Llamar a';
  static const String actionNavigateTo = 'Navegar a';
  static const String actionReserveAt = 'Reservar en';
  static const String actionDeliveryFrom = 'Pedir delivery de';

  // =============================================
  // Tooltips educacionales
  // =============================================
  static const String tooltipDCI =
      'Nombre científico del medicamento, no la marca comercial.\nEjemplo: "Ibuprofeno" (DCI) vs. "Advil" (marca)';
  static const String tooltipBioequivalencia =
      'Estudios que demuestran que el genérico tiene el mismo efecto que la medicina de marca. Certificado por DIGEMID.';
  static const String tooltipCopay =
      'Monto que pagas de tu bolsillo. Tu seguro cubre el resto.';
  static const String tooltipStockReliability =
      'Porcentaje de veces que la farmacia reportó stock correcto.';
  static const String tooltip434List =
      'Medicamentos esenciales según RM 220-2024-MINSA que farmacias deben tener.';

  // Errors
  static const String errorGeneric = 'Algo salió mal';
  static const String errorNoConnection = 'Sin conexión a internet';
  static const String errorTryAgain = 'Intentar de nuevo';
  static const String errorCoverageVerification =
      'Error al verificar cobertura';
  static const String errorPharmacySearch = 'Error al buscar farmacias';

  // Accessibility
  static const String a11yScanButton = 'Botón para escanear receta médica';
  static const String a11yBioGreen =
      'Semáforo verde: medicamento bioequivalente certificado';
  static const String a11yBioYellow =
      'Semáforo amarillo: genérico sin certificación de bioequivalencia';
  static const String a11yBioRed = 'Semáforo rojo: no es medicamento genérico';
  static const String a11yPharmacyCard =
      'Card de farmacia con información de stock y precio';
  static const String a11yCoverageCard =
      'Card de cobertura de seguro con desglose de copago';
  static const String a11yFilterChip = 'Filtro para ordenar farmacias por';
}

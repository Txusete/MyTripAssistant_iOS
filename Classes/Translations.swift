//
//  Translations.swift
//  MisRecetasDeCocina
//
//  Created by Txus C on 27.12.18.
//  Copyright © 2018 Nena Wapi Software Corp. All rights reserved.
//

import Foundation

class Translations: NSObject
{
    static let sharedInstance = Translations()
    fileprivate var _dictTranslations: Dictionary<String,Prompts> = Dictionary<String,Prompts>()
    
    ///Singleton
    fileprivate override init()
    {
        super.init()
        loadPrompts()
    }
    
    func loadPrompts()
    {
        //General
        _dictTranslations.updateValue(Prompts.init(Spanish: "Atención!",Catalan: "Atenció!",English: "Attention!",German: "Achtung!" ), forKey: "General_Attention")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Pregunta!",Catalan: "Pregunta!",English: "Question!",German: "Frage!" ), forKey: "General_Question")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Añadir",Catalan: "Afegir",English: "Add",German: "Hinzufügen" ), forKey: "General_Add")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Hecho",Catalan: "Fet",English: "Done",German: "Fertig" ), forKey: "General_Done")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Guardar",Catalan: "Desar",English: "Save",German: "Speichern" ), forKey: "General_Save")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Volver",Catalan: "Tornar",English: "Back",German: "Zurück" ), forKey: "General_Back")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Borrar",Catalan: "Esborrar",English: "Delete",German: "Löschen" ), forKey: "General_Delete")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Cancelar",Catalan: "Cancel·lar",English: "Cancel",German: "Stornieren" ), forKey: "General_Cancel")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Descartar Cambios",Catalan: "Descartar Canvis",English: "Discard Changes",German: "Änderugen verwerfen" ), forKey: "General_Discard changes")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Guardar cambios",Catalan: "Desar canvis",English: "Save changes",German: "Änderungen speichern" ), forKey: "General_Save changes")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Descartar Cambios",Catalan: "Descartar Canvis",English: "Discard Changes",German: "Änderugen verwerfen" ), forKey: "General_Discard changes")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Fecha:",Catalan: "Data:",English: "Date:",German: "Datum:" ), forKey: "General_Date")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Total Gastado:",Catalan: "Total Gastat:",English: "Total Spent:",German: "Gesamtausgaben:" ), forKey: "General_Spent")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Seleccionar Imagen",Catalan: "Seleccionar Imatge",English: "Select Image",German: "Bild auswählen" ), forKey: "General_Select image")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Elegir fuente de la imagen. \nSe recomienda utilizar imagenes en formato apaisado",Catalan: "Seleccionar orígen de la image. \nEs recomana utilitzar imatges en format apaisat",English: "Choose source of the image. \nIt is recommended to use images in landscape format",German: "Wählen Sie die Quelle des Bildes. \nEs wird empfohlen, Bilder im Querformat zu verwenden" ), forKey: "General_Select image source")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Ampliar Imagen",Catalan: "Ampliar Imatge",English: "Zoom in",German: "Bild vergrößern" ), forKey: "General_Zoom in")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Cámara",Catalan: "Càmera",English: "Camera",German: "Kamera" ), forKey: "General_Camera")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Galería",Catalan: "Galeria",English: "Gallery",German: "Fotogalerie" ), forKey: "General_Gallery")
         _dictTranslations.updateValue(Prompts.init(Spanish: "Este dispositivo no tiene cámara!",Catalan: "Aquest dispositiu no te càmera!",English: "This device doesnt have a camera!",German: "Dieses Gerät hat keine Kamera!" ), forKey: "General_No camera")
        
        //MainMenuTableViewController
        _dictTranslations.updateValue(Prompts.init(Spanish: "Mis Viajes",Catalan: "Els Meus Viatges",English: "My Trips",German: "Meine Reisen" ), forKey: "MainMenuTableViewController_my trips")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Añadir Viaje",Catalan: "Afegir Viatge",English: "Add Trip",German: "Reise hinzufügen" ), forKey: "MainMenuTableViewController_add trip")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Viaje Actual",Catalan: "Viatge Actual",English: "Current Trip",German: "Aktuelle Reise" ), forKey: "MainMenuTableViewController_current trip")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Mis Vehículos",Catalan: "Els Meus Vehícles",English: "My Vehicles",German: "Meine Fahrzeuge" ), forKey: "MainMenuTableViewController_my vehicles")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Mis Viajes",Catalan: "Els Meus Viatges",English: "My Trips",German: "Meine Reisen" ), forKey: "MainMenuTableViewController_my trips")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Configuración",Catalan: "Configuració",English: "Settings",German: "Einstellungen" ), forKey: "MainMenuTableViewController_settings")
         _dictTranslations.updateValue(Prompts.init(Spanish: "No se puede encontrar un viaje predeterminado. Configure uno de los viajes como Predeterminado (o cree uno), antes de usar esta función",Catalan: "No es pot trobar un viatge per defecte. Configureu un dels viatges com a Predeterminat (o creeu-lo), abans d’utilitzar aquesta funció",English: "A Default Trip cant be found. Please set one of the trips as Default (or create), before using this function",German: "Eine Default Trip kann nicht gefunden werden. Legen Sie eine der Reisen als Standard fest (oder erstellen), bevor Sie diese Funktion verwenden" ), forKey: "MainMenuTableViewController_error default trip")
        
        //MyTripsViewController
        _dictTranslations.updateValue(Prompts.init(Spanish: "Error recuperando Viajes",Catalan: "Error recuperant Viatges",English: "Error retrieving Trips",German: "Fehler beim Abrufen von Reisen" ), forKey: "MyTripsViewController_error retrieving trips")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Error borrando imagen de Viaje",Catalan: "Error esborrant imatge de Viatge",English: "Error deleting image Trip",German: "Fehler beim Löschen der Bildreise" ), forKey: "MyTripsViewController_error deleting image trip")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Error borrando Viaje",Catalan: "Error esborrant  Viatge",English: "Error deleting Trip",German: "Fehler beim Löschen der Reise" ), forKey: "MyTripsViewController_error deleting trips")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Eliminar Viaje",Catalan: "Eliminar Viatge",English: "Delete Trip",German: "Reise löschen" ), forKey: "MyTripsViewController_delete trips")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Está segur@ de querer eliminar este Viaje? Esta acción no puede deshacerse",Catalan: "Està segur de voler eliminar aquest Viatge? Aquesta acció no es pot desfer",English: "Are you sure you want to eliminate this Trip? This action cannot be undone",German: "Möchten Sie diese Reise wirklich löschen? Diese Aktion kann nicht rückgängig gemacht werden" ), forKey: "MyTripsViewController_delete trips info")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Error al eliminar la imagen de gastos",Catalan: "Error en suprimir la imatge de despeses",English: "Error deleting Expense image",German: "Fehler beim Löschen des Ausgabenbildes" ), forKey: "MyTripsViewController_error deleting image expense")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Error al eliminar el Gasto",Catalan: "Error al suprimir la Despesa",English: "Error deleting Expense",German: "Fehler beim Löschen der Ausgaben" ), forKey: "MyTripsViewController_error deleting expense")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Se produjo un error al recuperar los gastos asociados con este viaje",Catalan: "S'ha produït un error en recuperar les despeses associades a aquest viatge",English: "Error occurred while retrieving Expenses associated to this trip",German: "Beim Abrufen der mit dieser Reise verbundenen Kosten ist ein Fehler aufgetreten" ), forKey: "MyTripsViewController_error retrieving expenses")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Gastos para importar",Catalan: "Despeses per importar",English: "Expenses to import",German: "Kosten zu importieren" ), forKey: "MyTripsViewController_questionExpenseToImport")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Se ha encontrado un archivo de gastos exportado, que desea hacer?",Catalan: "S'ha trobat un fitxer de despeses exportades, que desitja fer?",English: "A file with exported expenses has been found, what would you like to do?",German: "Es wurde eine Datei mit den exportierten Ausgaben gefunden. Was möchten Sie tun?" ), forKey: "MyTripsViewController_questionExpenseToImportDetail")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Se ha encontrado un archivo de gastos de un viaje completo exportado, que desea hacer?",Catalan: "S'ha trobat un fitxer de despeses exportades d'un viatge complert, que desitja fer?",English: "A file with exported expenses for a full trip has been found, what would you like to do?",German: "Es wurde eine Datei mit den exportierten Ausgaben von eine voll Reise gefunden. Was möchten Sie tun?" ), forKey: "MyTripsViewController_questionExpenseToImportFullTripDetail")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Importar a un nuevo Viaje",Catalan: "Importar a un nou Viatge",English: "Import to a new Trip",German: "In eine neue Reise importieren" ), forKey: "MyTripsViewController_import2NewTrip")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Importar Viaje",Catalan: "Importar Viatge",English: "Import Trip",German: "Reise importieren" ), forKey: "MyTripsViewController_importTrip")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Combinar Viaje con otro existente",Catalan: "Combinar Viatge amb un d'existent",English: "Merge Trip with an existing one",German: "Reise mit einer bestehenden Reise zusammenführen" ), forKey: "MyTripsViewController_mergeTrip")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Importar a un Viaje existente",Catalan: "Importar a un Viatge existent",English: "Import to an existing Trip",German: "In eine bestehende Reise importieren" ), forKey: "MyTripsViewController_import2ExistingTrip")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Seleccionar Viaje al que importar los gastos",Catalan: "Seleccionar Viatge al que importar les Despeses",English: "Select Trip to import the expenses",German: "Wählen Sie eine Reise, um die Ausgaben zu importieren" ), forKey: "MyTripsViewController_selectTrip2ImportExpenses")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Borrar Archivo",Catalan: "Esborrar Fitxer",English: "Delete File",German: "Datei Löschen" ), forKey: "MyTripsViewController_deleteExpensesFile")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Archivo Borrado",Catalan: "Fitxer Esborrat",English: "File Deleted",German: "Datei Gelöscht" ), forKey: "MyTripsViewController_fileDeleted")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Error Borrando Archivo",Catalan: "Error Esborrant el Fitxer",English: "Error happened while deleting the file",German: "Beim Löschen der Datei ist ein Fehler aufgetreten" ), forKey: "MyTripsViewController_errorfileDeleted")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Error descomprimiendo gastos",Catalan: "Error descomprimint despeses",English: "Error unzipping expenses",German: "Fehler beim Entpacken der Ausgaben" ), forKey: "MyTripsViewController_errorUnzipping")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Error al insertar la fila en la tabla de gastos",Catalan: "Error al insertar una fila a la taula Despeses",English: "Error inserting row on Expenses table",German: "Fehler beim Einfügen einer Zeile in die Spesentabelle" ), forKey: "MyTripsViewController_errorInsertingRow")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Error al mover el archivo de imagen",Catalan: "Error al moure el fitxer d'imatge",English: "Error moving picture file",German: "Fehler beim Verschieben der Bilddatei" ), forKey: "MyTripsViewController_errorMovingimage")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Error al procesar el archivo de datos de gastos",Catalan: "Error al processar el fitxer de dades de despeses",English: "Error processing expenses data file",German: "Fehler beim Verarbeiten der Kostendatendatei" ), forKey: "MyTripsViewController_errorProcesingExpensesFile")
        
        //SettingsTableViewController
        _dictTranslations.updateValue(Prompts.init(Spanish: "Parámetros",Catalan: "Paràmetres",English: "Settings",German: "Einstellungen" ), forKey: "SettingsTableViewController_title")
        _dictTranslations.updateValue(Prompts.init(Spanish: "PARÁMETROS",Catalan: "PARÀMETRES",English: "SETTINGS",German: "EINSTELLUNGEN" ), forKey: "SettingsTableViewController_settings")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Idioma",Catalan: "Idioma",English: "Language",German: "Sprache" ), forKey: "SettingsTableViewController_language")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Seleccionar Idioma",Catalan: "Seleccionar Idioma",English: "Select Language",German: "Sprache auswählen" ), forKey: "SettingsTableViewController_language title")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Español",Catalan: "Español",English: "Español",German: "Español" ), forKey: "SettingsTableViewController_language spanish")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Català",Catalan: "Català",English: "Català",German: "Català" ), forKey: "SettingsTableViewController_language catalan")
        _dictTranslations.updateValue(Prompts.init(Spanish: "English",Catalan: "English",English: "English",German: "English" ), forKey: "SettingsTableViewController_language english")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Deutsch",Catalan: "Deutsch",English: "Deutsch",German: "Deutsch" ), forKey: "SettingsTableViewController_language german")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Distancia",Catalan: "Distància",English: "Distance",German: "Entfernung" ), forKey: "SettingsTableViewController_distance")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Volumen",Catalan: "Volum",English: "Volume",German: "Volume" ), forKey: "SettingsTableViewController_volume")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Fecha",Catalan: "Data",English: "Date",German: "Datum" ), forKey: "SettingsTableViewController_date")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Símbolo de Moneda",Catalan: "Símbol de Moneda",English: "Currency Symbol",German: "Währungszeichen" ), forKey: "SettingsTableViewController_currency")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Milla",Catalan: "Milla",English: "Mile",German: "Meile" ), forKey: "SettingsTableViewController_mile")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Litro",Catalan: "Litre",English: "Liter",German: "Liter" ), forKey: "SettingsTableViewController_liter")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Galón",Catalan: "Galó",English: "Galon",German: "Gallone" ), forKey: "SettingsTableViewController_galon")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Seleccionar Moneda",Catalan: "Seleccionar Moneda",English: "Select Currency",German: "Währung auswählen" ), forKey: "SettingsTableViewController_currencytitle")
        
        //CurrentTripViewController
        _dictTranslations.updateValue(Prompts.init(Spanish: "Resumen del Viaje",Catalan: "Resum del Viatge",English: "Trip Summary",German: "Zusammenfassung" ), forKey: "CurrentTripViewController_title")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Editar Viaje",Catalan: "Editar Viatge",English: "Edit Trip",German: "Reise Bearb." ), forKey: "CurrentTripViewController_edit trip")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Añadir Gasto",Catalan: "Afegir Despesa",English: "Add Expense",German: "Kosten Hinzufügen" ), forKey: "CurrentTripViewController_add expense")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Gestionar Gastos",Catalan: "Gestionar Despeses",English: "Manage Expenses",German: "Ausgaben verwalten" ), forKey: "CurrentTripViewController_manage expenses")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Lugares",Catalan: "Llocs",English: "Locations",German: "Standorte" ), forKey: "CurrentTripViewController_locations")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Vehicle:",Catalan: "Vehicle:",English: "Vehicle:",German: "Fahrzeug:" ), forKey: "CurrentTripViewController_vehicle")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Odómetro Inicial:",Catalan: "Odòmetre Inicial:",English: "Odometer Start:",German: "Anfäng. Kilometerzähler:" ), forKey: "CurrentTripViewController_odometer start")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Odómetro Final:",Catalan: "Odòmetre Final:",English: "Odometer End:",German: "Endkilometerzähler:" ), forKey: "CurrentTripViewController_odometer end")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Distancia Total del Viaje:",Catalan: "Distància Total del Viatge:",English: "Trip Total Distance:",German: "Gesamtstrecke der Reise:" ), forKey: "CurrentTripViewController_trip total distance")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Consumo Medio",Catalan: "Consum Mitjà",English: "Avge. Consumption",German: "Durchschnittl. Verbrauch" ), forKey: "CurrentTripViewController_avge consumption")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Distancia Media",Catalan: "Distància Mitjana",English: "Avge. Distance",German: "Durchschnittl. Entfernung" ), forKey: "CurrentTripViewController_avge distance")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Distancia Media x Repostaje",Catalan: "Distància Mitjana x Repostatje",English: "Avge. Distance x Refueling",German: "Durchschnit. Entfern. x Betank." ), forKey: "CurrentTripViewController_avge distance x refueling")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Gasolina",Catalan: "Benzina",English: "Gasoline",German: "Benzin" ), forKey: "CurrentTripViewController_petrol")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Comida",Catalan: "Menjar",English: "Food",German: "Essen" ), forKey: "CurrentTripViewController_food")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Peajes",Catalan: "Peatjes",English: "Tolls",German: "Maut" ), forKey: "CurrentTripViewController_Tolls")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Peajes/Parking",Catalan: "Peatjes/Parking",English: "Tolls/Parking",German: "Maut/Parking" ), forKey: "CurrentTripViewController_TollsParking")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Transporte",Catalan: "Transport",English: "Transport",German: "Transport" ), forKey: "CurrentTripViewController_transport")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Alojamiento",Catalan: "Allotjament",English: "Accomodation",German: "Unterkunft" ), forKey: "CurrentTripViewController_accomodation")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Otros",Catalan: "Altres",English: "Others",German: "Andere" ), forKey: "CurrentTripViewController_others")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Vehículo No Encontrado",Catalan: "Vehicle No Trobat",English: "Vehicle not Found",German: "Fahrzeug Nicht Gefunden" ), forKey: "CurrentTripViewController_vehicle not found")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Al menos 1 recibo de gasolina debe estar sin una Distancia para ignorar",Catalan: "Com a mínim, un rebut de gasolina no ha de tenir un valor de Distància per ignorar",English: "At least 1 petrol receipt must be without a Distance to ignore value",German: "Mindestens 1 Tankbeleg muss ohne Entfernungsangabe zu ignorieren sein" ), forKey: "CurrentTripViewController_error missing petrol without ignore")
        _dictTranslations.updateValue(Prompts.init(Spanish: "No hay suficientes datos para calcular promedios",Catalan: "No hi ha prou dades per calcular les mitjanes",English: "Not enough data to calculate averages",German: "Nicht genügend Daten, um Durchschnittswerte zu berechnen" ), forKey: "CurrentTripViewController_error not enoughdata")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Hubo un problema al guardar los cambios para este viaje, inténtelo de nuevo.",Catalan: "S'ha produït un problema en desar els canvis d’aquest viatge, torneu-ho a provar.",English: "There was a problem saving the changes for this Trip, please try again.",German: "Beim Speichern der Änderungen für diese Reise ist ein Fehler aufgetreten. Bitte versuchen Sie es erneut." ), forKey: "CurrentTripViewController_errorsavingchanges")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Hubo un problema al actualizar el cuentakilómetros para este vehículo.",Catalan: "S'ha produït un problema en actualitzar el comptaquilòmetres d’aquest vehicle.",English: "There was a problem updating the Odometer for this Vehicle.",German: "Beim Aktualisieren des Kilometerzählers für dieses Fahrzeug ist ein Problem aufgetreten." ), forKey: "CurrentTripViewController_errorUpdatingOdometer")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Ocurrió un error al calcular los valores promedio del vehículo",Catalan: "S'ha produït un error en calcular els valors mitjans del vehicle",English: "Error occurred while calculating Vehicle average values",German: "Fehler beim Berechnen der Fahrzeugmittelwerte" ), forKey: "CurrentTripViewController_errorCalculatingVehicleAvges")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Se produjo un error al recuperar los valores de consumo promedio del vehículo",Catalan: "S'ha produït un error en recuperar els valors de consum mitjà del vehicle",English: "Error occurred while retrieving Vehicle average consumption values",German: "Fehler beim Abrufen der durchschnittlichen Fahrzeugverbrauchswerte" ), forKey: "CurrentTripViewController_errorRetrievingavgeValues")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Hubo un problema al guardar los cambios para este Vehículo, inténtelo de nuevo.",Catalan: "S'ha produït un problema en desar els canvis d’aquest Vehicle, torneu-ho a provar.",English: "There was a problem saving the changes for this Vehicle, please try again.",German: "Beim Speichern der Änderungen für dieses Fahrzeug ist ein Fehler aufgetreten. Bitte versuchen Sie es erneut." ), forKey: "CurrentTripViewController_errorsavingchangesVehicle")
        _dictTranslations.updateValue(Prompts.init(Spanish: "¿Usar imagen seleccionada?",Catalan: "Utilitzar la imatge seleccionada?",English: "Use Selected Image?",German: "Ausgewähltes Bild verwenden?" ), forKey: "CurrentTripViewController_useSelectedImage")
        _dictTranslations.updateValue(Prompts.init(Spanish: "¿Quieres usar la imagen seleccionada para tu viaje?",Catalan: "Voleu utilitzar la imatge seleccionada per al vostre viatge?",English: "Do you want to use the selected image for your Trip?",German: "Möchten Sie das ausgewählte Bild für Ihre Reise verwenden?" ), forKey: "CurrentTripViewController_useSelectedImageDetail")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Sí - Reemplazar actual",Catalan: "Sí - Substitueix l'actual",English: "Yes - Replace current",German: "Ja - Vorhandene ersetzen" ), forKey: "CurrentTripViewController_yesreplacecurrent")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Este viaje no tiene gastos todavía, no hay lugares para mostrar",Catalan: "Aquest viatge encara no té despeses, no hi ha llocs per mostrar",English: "This Trip has no expenses yet, there are no locations to show",German: "Diese Reise hat noch keine Kosten, es gibt keine Orte zu zeigen" ), forKey: "CurrentTripViewController_noLocationsToShow")
        
        //TripLocations
        _dictTranslations.updateValue(Prompts.init(Spanish: "Yo!",Catalan: "Jo!",English: "Me!",German: "Ich!" ), forKey: "TripLocations_Me")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Ubicación actual:",Catalan: "Ubicació actual:",English: "Current location:",German: "Aktueller Standort" ), forKey: "TripLocations_CurrentLocation")
         _dictTranslations.updateValue(Prompts.init(Spanish: "Mi Ubicación",Catalan: "La Meva Ubicació",English: "My Location",German: "Mein Standort" ), forKey: "TripLocations_MyLocation")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Gastado",Catalan: "Gastat",English: "Spent",German: "Verbraucht" ), forKey: "TripLocations_Spent")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Ubicación",Catalan: "Ubicació",English: "Location",German: "Standort" ), forKey: "TripLocations_Location")
        
        //ExpensesViewController
        _dictTranslations.updateValue(Prompts.init(Spanish: "Gastos del Viaje",Catalan: "Despeses del Viatge",English: "Trip Expenses",German: "Reisekosten" ), forKey: "ExpensesViewController_title")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Gastos",Catalan: "Despeses",English: "Expenses",German: "Kosten" ), forKey: "ExpensesViewController_ExpensesHeader")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Viaje",Catalan: "Viatge",English: "Trip",German: "Reise" ), forKey: "ExpensesViewController_TripHeader")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Hubo un problema al guardar la distancia total para este viaje, por favor intentelo nuevamente.",Catalan: "S'ha produït un problema en desar la distància total d'aquest viatge, torneu-ho a provar.",English: "There was a problem saving the total distance for this Trip, please try again.",German: "Beim Speichern der Gesamtdistanz für diese Reise ist ein Problem aufgetreten. Bitte versuchen Sie es erneut." ), forKey: "ExpensesViewController_errorSavingDistance")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Eliminar Gasto",Catalan: "Eliminar Despesa",English: "Delete Expense",German: "Kosten Löschen" ), forKey: "ExpensesViewController_deleteExpense")
        _dictTranslations.updateValue(Prompts.init(Spanish: "¿Estás seguro de que quieres eliminar este gasto? Esta acción no se puede deshacer",Catalan: "Esteu segur que voleu eliminar aquesta despesa? Aquesta acció no es pot desfer",English: "Are you sure you want to eliminate this Expense? This action cannot be undone",German: "Möchten Sie diese Kosten wirklich beseitigen? Diese Aktion kann nicht rückgängig gemacht werden" ), forKey: "ExpensesViewController_deleteExpenseDetail")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Exportar",Catalan: "Exportar",English: "Export",German: "Exportieren" ), forKey: "ExpensesViewController_exportExpenses")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Tipo de Gasto\tFecha\tDescripción\tValor\tMoneda\tLugar/Desde\tHasta\tPrecio x l/gal\tOdómetro\tKm/m a ignorar\tComentarios",Catalan: "Tipus de Despesa\tData\tDescripció\tValor\tMoneda\tLloc/Desde\tFins\tPreu x l/gal\tOdòmetre\tKm/m a ignorar\tComentaris",English: "Expense Type\tDate\tDescription\tValue\tCurrency\tLocation/From\tto\tPrice x l/gal\tOdometer\tKm/m to ignore\tComments",German: "Kostenart\tDatum\tBeschreibung\tWert\tWährungszeichen\tStandort/Von\tBis\tPreis x l/gal\tOdometer\tKm/m zu ignorieren\tBemerkungen" ), forKey: "ExpensesViewController_exportExpensesHeader")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Error guardando fichero de reporte de gastos",Catalan: "Error desant fitxer de report de despeses",English: "Error saving expense report file",German: "Error saving expense report file" ), forKey: "ExpensesViewController_errorsavingExpenseReport")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Resumen de Gastos del Viaje",Catalan: "Resum de Despeses del Viatge",English: "Expenses Summary for Trip",German: "Ausgabenübersicht für die Reise" ), forKey: "ExpensesViewController_reportSubject")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Gasto del Viaje",Catalan: "Despesa del Viatge",English: "Expense from Trip",German: "Kosten für die Reise" ), forKey: "ExpensesViewController_reportSubjectSingleExpense")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Reporte creado por My Asistente de Viaje(tm)",Catalan: "Report creat per El Meu Assistent de Viatge(tm)",English: "Report created by My Trip Assistant(tm)",German: "Bericht erstellt von Mein Reiseassistent(tm)" ), forKey: "ExpensesViewController_reportCretedBy")
        _dictTranslations.updateValue(Prompts.init(Spanish: "No se ha podido encontrar ninguna cuenta de Email configurada en este dispositivo, imposible enviar el reporte",Catalan: "No s'ha pogut trobar cap compte d'Email configurada en aquest dispositiu, impossible enviar el report",English: "It was not possible to find a configured E-mail accouint on this device, impossible to send the report",German: "Es konnte kein auf diesem Gerät konfiguriertes E-Mail-Konto gefunden werden. Der Bericht konnte nicht gesendet werden" ), forKey: "ExpensesViewController_errorEmailAccount")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Resumen del Gasto",Catalan: "Resum de la Despesa",English: "Expense Summary",German: "Ausgabenübersicht" ), forKey: "ExpensesViewController_singleReportExpenseSummary")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Tipo de Gasto:",Catalan: "Tipus de Despesa:",English: "Expense Type:",German: "Kostenart:" ), forKey: "ExpensesViewController_singleReportExpenseType")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Lugar/Desde:",Catalan: "Lloc/Des de:",English: "Location/From:",German: "Standort/Von:" ), forKey: "ExpensesViewController_singleReportExpenseFrom")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Por Tipo",Catalan: "Per Tipus",English: "By Type",German: "Nach Typ" ), forKey: "ExpensesViewController_sortByType")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Por Fecha",Catalan: "Per Data",English: "By Date",German: "Nach Datum" ), forKey: "ExpensesViewController_sortByDate")
        
        //AddExpenseViewController
        _dictTranslations.updateValue(Prompts.init(Spanish: "Nuevo Gasto",Catalan: "Nova Despesa",English: "New Expense",German: "Neue Kosten" ), forKey: "AddExpenseViewController_title")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Editar Gasto",Catalan: "Editar Despesa",English: "Edit Expense",German: "Kosten bearb." ), forKey: "AddExpenseViewController_titleModif")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Descripción:",Catalan: "Descripció:",English: "Description:",German: "Beschreibung:" ), forKey: "AddExpenseViewController_description")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Fecha del Gasto:",Catalan: "Data de la Despesa:",English: "Expense Date:",German: "Ausgabedatum:" ), forKey: "AddExpenseViewController_expensedate")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Lugar:",Catalan: "Lloc:",English: "Location:",German: "Standorte:" ), forKey: "AddExpenseViewController_location1")
        _dictTranslations.updateValue(Prompts.init(Spanish: "De:",Catalan: "De:",English: "From:",German: "Von:" ), forKey: "AddExpenseViewController_from")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Hasta:",Catalan: "Fins:",English: "To:",German: "Bis:" ), forKey: "AddExpenseViewController_to")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Precio x ",Catalan: "Preu x ",English: "Price x ",German: "Preis x" ), forKey: "AddExpenseViewController_pricexliter")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Odómetro:",Catalan: "Odòmetre:",English: "Odometer:",German: "Odometer:" ), forKey: "AddExpenseViewController_odometer")
        _dictTranslations.updateValue(Prompts.init(Spanish: "a Ignorar:",Catalan: "a Ignorar:",English: "to Ignore:",German: "zu Ignorieren:" ), forKey: "AddExpenseViewController_km2ignore")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Comentarios:",Catalan: "Comentaris:",English: "Comments:",German: "Bemerkungen:" ), forKey: "AddExpenseViewController_comments")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Gasto no guardado!",Catalan: "Despesa no desada!",English: "Expense not saved!",German: "Kosten nicht gespeichert!" ), forKey: "AddExpenseViewController_expensenotsaved")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Los cambios efectuados a este Gasto no han sido guardados, està segur@ de querer descartar los cambios?",Catalan: "Els canvis efectuats a aquesta Despesa no han estat guardats, està segur@ de voler descartar els canvis?",English: "The changes done to this Expense are not saved, are you sure you want to discard the changes?",German: "Die an dieser Ausgabe vorgenommenen Änderungen wurden nicht gespeichert. Möchten Sie die Änderungen wirklich verwerfen?" ), forKey: "AddExpenseViewController_expensenotsaveddetail")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Hubo un problema al guardar los cambios para este Gasto, inténtelo de nuevo.",Catalan: "S'ha produït un problema en desar els canvis d’aquesta Despesa, torneu-ho a provar.",English: "There was a problem saving the changes for this Expense, please try again.",German: "Beim Speichern der Änderungen für diese Kosten ist ein Fehler aufgetreten. Bitte versuchen Sie es erneut." ), forKey: "AddExpenseViewController_errorsavingexpensedetail")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Hubo un problema al guardar los cambios para este Gasto, Viaje actual no encontrado.",Catalan: "S'ha produït un problema en desar els canvis d’aquesta Despesa, viatge actual no trobat.",English: "There was a problem saving the changes for this Expense, current Trip not found.",German: "Beim Speichern der Änderungen für diese Kosten ist ein Fehler aufgetreten. Aktuelle Reise nicht gefunden" ), forKey: "AddExpenseViewController_errorsavingexpensedetail2")
        _dictTranslations.updateValue(Prompts.init(Spanish: "¿Está seguro de que desea modificar los datos para este Gasto? Los cambios no se pueden deshacer.",Catalan: "Esteu segur que voleu modificar les dades d'aquesta Despesa? No es poden desfer els canvis",English: "Are you sure you want to modify the data for this Expense? The changes cannot be undone",German: "Möchten Sie die Daten für diese Ausgabe wirklich ändern? Die Änderungen können nicht rückgängig gemacht werden" ), forKey: "AddExpenseViewController_modifyexpensedetail")
        _dictTranslations.updateValue(Prompts.init(Spanish: "El valor del odómetro no puede ser más pequeño que el valor actual del odómetro de viaje",Catalan: "El valor del comptaquilòmetres no pot ser més petit que el valor actual del odòmetre del viatge",English: "The Odometer value cannot be smaller than the current Trip Odometer value",German: "Der Kilometerzählerwert kann nicht kleiner als der aktuelle Wert des Kilometerzählers sein" ), forKey: "AddExpenseViewController_odometertoolow")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Por favor llene el Nombre del Gasto, Valor, Precio x",Catalan: "Si us plau, ompliu el Nom de despesa, el Valor, el Preu x",English: "Please fill the Expense Name,Value,Price x",German: "Bitte geben Sie den Namen, den Wert und den Preis der Kosten x" ), forKey: "AddExpenseViewController_errorfieldsmissing1")
        _dictTranslations.updateValue(Prompts.init(Spanish: "y campos de odómetro al menos",Catalan: "i els camps d’odòmetre almenys",English: "and odometer fields at least",German: "und mindestens Kilometerzählerfelder ein" ), forKey: "AddExpenseViewController_errorfieldsmissing2")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Por favor, rellene los campos Nombre de gasto y Valor al menos",Catalan: "Si us plau, ompliu els camps Nom i valor com a mínim",English: "Please fill the Expense Name and Value fields at least",German: "Bitte füllen Sie mindestens die Felder Name und Wert der Ausgaben aus" ), forKey: "AddExpenseViewController_errorfieldsmissing3")
        _dictTranslations.updateValue(Prompts.init(Spanish: "La ubicación actual no se puede recuperar",Catalan: "No es pot recuperar la ubicació actual",English: "Current Location cannot be retrieved",German: "Aktueller Standort kann nicht abgerufen werden" ), forKey: "AddExpenseViewController_locationcantberetrieved")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Detect",Catalan: "Detect",English: "Detect",German: "Entdecken" ), forKey: "AddExpenseViewController_detectlocation")
        
        //AddTripViewController
        _dictTranslations.updateValue(Prompts.init(Spanish: "Nuevo Viaje",Catalan: "Nou Viatge",English: "New Trip",German: "Neue Reise" ), forKey: "AddTripViewController_title")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Editar Viaje",Catalan: "Editar Viatge",English: "Edit Trip",German: "Reise Bearb." ), forKey: "AddTripViewController_titleModif")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Nombre del Viaje:",Catalan: "Nom del Viatge:",English: "Trip Name:",German: "Reise Name:" ), forKey: "AddTripViewController_tripname")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Establecer como viaje actual:",Catalan: "Estableix com a viatge actual",English: "Set as Current Trip:",German: "Als aktuelle Reise einstellen:" ), forKey: "AddTripViewController_setascurrenttrip")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Fecha de Inicio:",Catalan: "Data d'Inici:",English: "Start Date:",German: "Anfangsdatum:" ), forKey: "AddTripViewController_startDate")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Descripción del Viaje",Catalan: "Descripció del Viatge",English: "Trip Description",German: "Reisebeschreibung" ), forKey: "AddTripViewController_tripdescription")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Vehículo a Utilizar",Catalan: "Vehícle a Utilitzar",English: "Vehicle to Use",German: "Fahrzeug zu verwenden" ), forKey: "AddTripViewController_vehicle2use")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Viaje no guardado!",Catalan: "Viatge no desat!",English: "Trip not saved!",German: "Reise nicht gespeichert!" ), forKey: "AddTripViewController_tripnotsaved")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Los cambios efectuados a este Viaje no han sido guardados, està segur@ de querer descartar los cambios?",Catalan: "Els canvis efectuats a aquest Viatge no han estat guardats, està segur@ de voler descartar els canvis?",English: "The changes done to this Trip are not saved, are you sure you want to discard the changes?",German: "Die an dieser Reise vorgenommenen Änderungen wurden nicht gespeichert. Möchten Sie die Änderungen wirklich verwerfen?" ), forKey: "AddTripViewController_tripnotsaveddetail")
         _dictTranslations.updateValue(Prompts.init(Spanish: "¿Está seguro de que desea modificar los datos para este Viaje? Los cambios no se pueden deshacer.",Catalan: "Esteu segur que voleu modificar les dades d'aquest Viatge? No es poden desfer els canvis",English: "Are you sure you want to modify the data for this Trip? The changes cannot be undone",German: "Möchten Sie die Daten für diese Reise wirklich ändern? Die Änderungen können nicht rückgängig gemacht werden" ), forKey: "AddTripViewController_modifytripdetail")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Hubo un problema al guardar los cambios para este Viaje, inténtelo de nuevo.",Catalan: "S'ha produït un problema en desar els canvis d’aquest Viatge, torneu-ho a provar.",English: "There was a problem saving the changes for this Trip, please try again.",German: "Beim Speichern der Änderungen für diese Reise ist ein Fehler aufgetreten. Bitte versuchen Sie es erneut." ), forKey: "AddTripViewController_errorsavingtrip")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Por favor, rellene los campos Nombre del viaje y Inicio del cuentakilómetros para poder crear un viaje",Catalan: "Si us plau, empleneu els camps del nom del viatge i l’hàmetre per poder crear un viatge",English: "Please fill the Trip Name and Odometer Start fields to be able to create a Trip",German: "Bitte füllen Sie die Felder Reise Name und Kilometerzähler Start aus, um eine Reise erstellen zu können" ), forKey: "AddTripViewController_addfieldtocreatetrip1")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Por favor, rellene el campo Nombre del viaje para poder crear un viaje",Catalan: "Si us plau, empleneu el camp Nom del viatge per crear un viatge",English: "Please fill the Trip Name field to be able to create a Trip",German: "Bitte füllen Sie das Feld Reise Name aus, um eine Reise erstellen zu können" ), forKey: "AddTripViewController_addfieldtocreatetrip2")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Por favor seleccione un vehículo para poder crear un viaje",Catalan: "Seleccioneu un vehicle per poder crear un viatge",English: "Please select a Vehicle to be able to create a Trip",German: "Bitte wählen Sie ein Fahrzeug aus, um eine Reise erstellen zu können" ), forKey: "AddTripViewController_addfieldtocreatetrip3")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Hubo un problema al modificar los valores de Viaje predeterminados",Catalan: "S'ha produït un problema en modificar els valors per defecte del Viatge",English: "There was a problem modifying the default trip values",German: "Beim Ändern der Standardwerte für die Reise sind Probleme aufgetreten" ), forKey: "AddTripViewController_errormodifyingstandardvalues")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Error recuperando Vehículos",Catalan: "Error recuperant Vehicles",English: "Error retrieving Vehicles",German: "Fehler beim Abrufen von Fahrzeugen" ), forKey: "AddTripViewController_errorretrievingvehivles")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Media:",Catalan: "Mitja:",English: "Avge:",German: "Durchs:" ), forKey: "AddTripViewController_average")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Nivel Depósito Combustible:",Catalan: "Nivell Dipòsit Combustible:",English: "Fuel Tank Level:",German: "Kraftstoffstand:" ), forKey: "AddTripViewController_fuelLevel")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Lleno",Catalan: "Ple",English: "Full",German: "Voll" ), forKey: "AddTripViewController_fuelFull")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Vacío",Catalan: "Buit",English: "Empty",German: "Leer" ), forKey: "AddTripViewController_fuelEmpty")
        
        //SelectDateViewController
        _dictTranslations.updateValue(Prompts.init(Spanish: "Seleccionar Fecha",Catalan: "Seleccionar Data",English: "Select Date",German: "Datum Auswählen" ), forKey: "SelectDateViewController_title")
        
        //VehiclesViewControler
        _dictTranslations.updateValue(Prompts.init(Spanish: "Mis Vehículos",Catalan: "Els Meus Vehicles",English: "My Vehicles",German: "Meine Fahrzeuge" ), forKey: "VehiclesViewControler_title")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Eliminar Vehículo",Catalan: "Eliminar Vehicle",English: "Delete Vehicle",German: "Fahrzeug Löschen" ), forKey: "VehiclesViewControler_deleteVehicle")
        _dictTranslations.updateValue(Prompts.init(Spanish: "¿Está seguro de que quiere eliminar este Vehículo? Esta acción no se puede deshacer",Catalan: "Esteu segur que voleu eliminar aquest Vehicle? Aquesta acció no es pot desfer",English: "Are you sure you want to eliminate this Vehicle? This action cannot be undone",German: "Möchten Sie dieses Fahrzeug wirklich beseitigen? Diese Aktion kann nicht rückgängig gemacht werden" ), forKey: "VehiclesViewControler_deleteVehicleDetail")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Error borrando Vehículo",Catalan: "Error esborrant  Vehicle",English: "Error deleting Vehicle",German: "Fehler beim Löschen den Fahrzeug" ), forKey: "VehiclesViewControler_deleteVehicleError")
        
        //AddVehicleViewController
        _dictTranslations.updateValue(Prompts.init(Spanish: "Nuevo Vehículo",Catalan: "Nou Vehicle",English: "New Vehicle",German: "Neues Fahrzeug" ), forKey: "AddVehicleViewController_title")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Editar Vehículo",Catalan: "Editar Vehicle",English: "Edit Vehicle",German: "Fahrzeug Bearb." ), forKey: "AddVehicleViewController_titleModif")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Nombre del Vehículo:",Catalan: "Nom del Vehicle:",English: "Vehicle Name:",German: "Fahrzeugname:" ), forKey: "AddVehicleViewController_vehiName")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Vehículo no guardado!",Catalan: "Vehicle no desat!",English: "Vehicle not saved!",German: "Fahrzeug nicht gespeichert!" ), forKey: "AddVehicleViewController_vehiclenotsaved")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Los cambios efectuados a este Vehículo no han sido guardados, está segur@ de querer descartar los cambios?",Catalan: "Els canvis efectuats a aquest Vehicle no han estat guardats, està segur@ de voler descartar els canvis?",English: "The changes done to this Vehicle are not saved, are you sure you want to discard the changes?",German: "Die an diesem Fahrzeug vorgenommenen Änderungen wurden nicht gespeichert. Möchten Sie die Änderungen wirklich verwerfen?" ), forKey: "AddVehicleViewController_vehiclenotsaveddetail")
        _dictTranslations.updateValue(Prompts.init(Spanish: "¿Está seguro de que desea modificar los datos de este Vehículo? Los cambios no se pueden deshacer.",Catalan: "Esteu segur que voleu modificar les dades d'aquest Vehicle? No es poden desfer els canvis",English: "Are you sure you want to modify the data for this Vehicle? The changes cannot be undone",German: "Möchten Sie die Daten für dieses Fahrzeug wirklich ändern? Die Änderungen können nicht rückgängig gemacht werden" ), forKey: "AddVehicleViewController_modifyvehicledetail")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Hubo un problema al guardar los cambios de este Vehículo, inténtelo de nuevo.",Catalan: "S'ha produït un problema en desar els canvis d’aquest Vehicle, torneu-ho a provar.",English: "There was a problem saving the changes for this Vehicle, please try again.",German: "Beim Speichern der Änderungen für dieses Fahrzeug ist ein Fehler aufgetreten. Bitte versuchen Sie es erneut." ), forKey: "AddVehicleViewController_errorsavingvehicle")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Por favor, rellene los campos Nombre del vehículo y Odómetro",Catalan: "Si us plau, empleneu els camps del nom del vehicle i de l’odòmetre",English: "Please fill the Vehicle Name and the Odometer fields",German: "Bitte füllen Sie die Felder Fahrzeugname und Kilometerzähler aus" ), forKey: "AddVehicleViewController_missingFields")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Hubo un problema al guardar los cambios para este Vehículo, inténtelo de nuevo.",Catalan: "S'ha produït un problema en desar els canvis d’aquest Vehicle, torneu-ho a provar.",English: "There was a problem saving the changes for this Vehicle, please try again.",German: "Beim Speichern der Änderungen für dieses Fahrzeug ist ein Fehler aufgetreten. Bitte versuchen Sie es erneut." ), forKey: "AddVehicleViewController_errorsavingchanges")
        
        //ExportMethodsTableViewController
        _dictTranslations.updateValue(Prompts.init(Spanish: "Exportar...",Catalan: "Exportar...",English: "Export...",German: "Export..." ), forKey: "ExportMethodsTableViewController_Title")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Por Email",Catalan: "Per Email",English: "By Email",German: "Per Email" ), forKey: "ExportMethodsTableViewController_byemail")
        _dictTranslations.updateValue(Prompts.init(Spanish: "Por AirDrop a otro dispositivo",Catalan: "Per AirDrop a un altre dispositiu",English: "By AirDrop to another device",German: "Per AirDrop auf ein anderes Gerät" ), forKey: "ExportMethodsTableViewController_byairdrop")
       
    }
    
    func getPrompt4Key(_ a_key:String) -> String
    {
        switch Config.APP_LANGUAGE {
        case .SPANISH:
            return _dictTranslations[a_key]?.Spanish ?? String(a_key.split(separator: "_")[1])
        case .CATALAN:
            return _dictTranslations[a_key]?.Catalan ?? String(a_key.split(separator: "_")[1])
        case .ENGLISH:
            return _dictTranslations[a_key]?.English ?? String(a_key.split(separator: "_")[1])
        case .GERMAN:
            return _dictTranslations[a_key]?.German ?? String(a_key.split(separator: "_")[1])
        default:
            return ""
        }
        
    }
    
}

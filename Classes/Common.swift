//
//  Common.swift
//  MisRecetasDeCocina
//
//  Created by Txus C on 30/7/18.
//  Copyright © 2018 Nena Wapi Software Corp. All rights reserved.
//

import Foundation
import UIKit
import CoreLocation
import MapKit

enum UNITS {
    case METRIC
    case IMPERIAL
}

struct Vehicle {
    var ID = 0
    var VehicleName = ""
    var VehicleImagePath = ""
    var AvgeConsumptionx100 = 0.0
    var AvgeConsumption = 0.0
    var AvgeDistancePerLitre = 0.0
    var Odometer = 0.0
    var AvgeDistanceRefueling = 0.0
    var DefaultVehicle = false
}

struct Trip {
    var ID = 0
    var VehicleID = 0
    var TripName = ""
    var TripStartDate = Date()
    var AvgeConsumptionx100 = 0.0
    var AvgeConsumption = 0.0
    var AvgeDistancePerLitre = 0.0
    var OdometerStart = 0.0
    var OdometerEnd = 0.0
    var AvgeDistanceRefueling = 0.0
    var DefaultTrip = false
    var TotalDistance = 0.0
    var TotalMoney = 0.0
    var TripDescription = ""
    var TripImagePath = ""
    var FuelTankLevel = 1
}

struct Expense {
    var ID = 0
    var TripID = 0
    var ExpenseType = EXPENSE_TYPE.OTHERS
    var ExpenseDescription = ""
    var ExpenseDate = Date()
    var Comments = ""
    var ExpenseImagePath = ""
    var Location1 = ""
    var Location2 = ""
    var PricexLiter = 0.0
    var OdometerStart = 0.0
    var OdometerEnd = 0.0
    var ExpenseValue = 0.0
    var Distance2Ignore = 0.0
    var CurrencyUsed = "€"
}

struct Place {
    var Location: CLLocation?
    var Expens = Expense()
    var Description = ""
}

struct Prompts
{
    var Spanish: String = ""
    var Catalan: String = ""
    var English: String = ""
    var German: String = ""
}

enum EXPENSE_TYPE {
    case PETROL
    case TOLLS
    case ACCOMODATION
    case TRANSPORT
    case FOOD
    case OTHERS
}

enum DATE_CALLER {
    case NEW_TRIP
    case EDIT_TRIP
    case NEW_EXPENSE
    case MODIFY_EXPENSE
}

enum LANGUAGE
{
    case CATALAN
    case SPANISH
    case ENGLISH
    case GERMAN
    case ANY
}

enum DELEGATE_REASON {
    case LOCATION1
    case LOCATION2
    case ERROR
    case LOCATION_OBJECT
    case USER_LOCATION
}

class CustomPointAnnotation: MKPointAnnotation {
    var tag: Int!
}

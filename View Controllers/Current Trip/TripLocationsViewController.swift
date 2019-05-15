//
//  TripLocationsViewController.swift
//  My Trip Assistant
//
//  Created by Txus C on 14.04.19.
//  Copyright © 2019 NenaWapiCorp. All rights reserved.
//

import UIKit
import MapKit
import NotificationBannerSwift
import CoreLocation

class TripLocationsViewController: UIViewController,LocationManagerDelegate, MKMapViewDelegate {

    var _currentTrip: Trip?
    var _expenses = [Expense]()
    
    @IBOutlet var mapTripLocations: MKMapView!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        self.mapTripLocations.delegate=self
        Config.sharedInstance.locationManager.delegate = self
        self.mapTripLocations.showsUserLocation = true
        mapTripLocations.showsScale = true
        mapTripLocations.showsCompass = true
        mapTripLocations.showsBuildings = true
        mapTripLocations.showsPointsOfInterest = true
       // getExpensesForTrip(trip)
        //afegim una expense que representa el usuari actual
       // Config.sharedInstance.locationManager.getCurrentPlaceForLocation(DELEGATE_REASON.USER_LOCATION)
        
        for expense in _expenses {
            if(expense.Location1.trimmingCharacters(in: .whitespacesAndNewlines) != "") {
                Config.sharedInstance.locationManager.getLocationForPlaceCalled(expense.Location1, andExpense: expense)
            }
            if(expense.Location2.trimmingCharacters(in: .whitespacesAndNewlines) != "") {
                Config.sharedInstance.locationManager.getLocationForPlaceCalled(expense.Location2, andExpense: expense)
            }
        }
        
        loadPrompts()
    }
    @IBAction func defaultViewButton_clicked(_ sender: Any) {
        mapTripLocations.mapType = .standard
    }
    @IBAction func satViewButton_clicked(_ sender: Any) {
        mapTripLocations.mapType = .satellite
    }
    @IBAction func hibridViewButtonClicked(_ sender: Any) {
        mapTripLocations.mapType = .hybrid
    }
    
    @IBAction func centerOnMeButton_Clicked(_ sender: Any) {
        mapTripLocations.setUserTrackingMode(MKUserTrackingMode.follow, animated: true)
    }
    @IBAction func centerRouteButton_Clicked(_ sender: Any) {
        setVisibleRectToFitPlaces()
    }
    
    @IBAction func showTrafficButton_Clicked(_ sender: Any) {
        mapTripLocations.showsTraffic = true
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        Config.sharedInstance.locationManager.delegate = nil
    }
    
    // MARK: ************** Load Prompts  ********************
    func loadPrompts()
    {
        self.title = Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_locations")
    }
    // MARK: ******************* Calculations ********************
    func getExpensesForTrip(_ trip: Trip) {
        var bSuccess = false
        var strError = ""
        var dictExpenses = Dictionary<Int,[Any?]>()
        
        self._expenses.removeAll()
        
        (dictExpenses, bSuccess,strError) = SQLiteWrapper.sharedInstance.searchWithQuery("SELECT _rowid_, TripID, ExpenseType, ExpenseDescription, ExpenseDate, Comments, ImagePath, Location1, Location2, PricexLiter, OdometerStart, OdometerEnd, Value, Distance2Ignore FROM Expenses WHERE TripID = \(trip.ID) ORDER BY ExpenseDate ASC", forTypes: ["Int64","Int","String","String","Date","String","String","String","String","Double","Double","Double","Double","Double"])
        
        if(!bSuccess) {
            //Error occurred while retrieving Expenses
            let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_error retrieving expenses"), subtitle: strError , style: .warning)
            banner.show()
        } else {
            for rawExpense in dictExpenses.values {
                if let expense = Tools.decodeExpenseFromArray(rawExpense) {
                    _expenses.append(expense)
                }
            }
        }
    }
    
    func setVisibleRectToFitPlaces() {
        
        let annotations = self.mapTripLocations.annotations
        var rect = MKMapRect()
        var maxX = -999999999.0
        var minX = 999999999.0
        var maxY = -999999999.0
        var minY = 999999999.0
        
        if(annotations.count>1){
            for annotation in annotations {
                let point = MKMapPoint(annotation.coordinate)
                
                if(point.x > maxX) {
                    maxX = point.x
                }
                
                if(point.x < minX) {
                    minX = point.x
                }
                
                if(point.y > maxY) {
                    maxY = point.y
                }
                
                if(point.y < minY) {
                    minY = point.y
                }
            }
        
            rect = MKMapRect(x: minX-1000, y: minY-1000, width: 0, height: 0)
            rect = rect.union(MKMapRect(x: maxX+1000, y: maxY+1000,width: 0,height: 0))
            
            self.mapTripLocations.setVisibleMapRect(rect, animated: true)
        }
    }
    func getOrderForExpense(_ expense:Expense) -> Int {
        for i in 0 ..< _expenses.count {
            if(_expenses[i].ID == expense.ID) {
                return i
            }
        }
        
        return -1
    }

    // MARK: **************** LocationManager Delegate **********
    func LocationManagerFinishedLoadingData(reason: DELEGATE_REASON, withObject a_item: Any?) {
        switch reason {
        case .USER_LOCATION:
            if let place = a_item as? CLLocation {
                let center = CLLocationCoordinate2D(latitude: place.coordinate.latitude, longitude: place.coordinate.longitude)
                let region = MKCoordinateRegion(center: center, span: MKCoordinateSpan(latitudeDelta: 0.03, longitudeDelta: 0.03))
                self.mapTripLocations.setRegion(region, animated: true)
                
                let pin = CustomPointAnnotation()
                pin.coordinate = place.coordinate
                //Me!
                pin.title = Translations.sharedInstance.getPrompt4Key("TripLocations_Me")
                //Current location:
                pin.subtitle = "\(Translations.sharedInstance.getPrompt4Key("TripLocations_CurrentLocation")) \(place.coordinate.latitude) -  \(place.coordinate.longitude)"
                self.mapTripLocations.addAnnotation(pin)
                pin.tag = -1
                
                self.setVisibleRectToFitPlaces()
            }
            break
        case .LOCATION1:
           break
        case .LOCATION2:
           break
        case .LOCATION_OBJECT:
            if let place = a_item as? Place {
                let center = CLLocationCoordinate2D(latitude: place.Location!.coordinate.latitude, longitude: place.Location!.coordinate.longitude)
                let region = MKCoordinateRegion(center: center, span: MKCoordinateSpan(latitudeDelta: 0.03, longitudeDelta: 0.03))
                self.mapTripLocations.setRegion(region, animated: true)
                
                let pin = CustomPointAnnotation()
                pin.coordinate = place.Location!.coordinate
                pin.title = Tools.toStringLocalizedFromExpenseType(place.Expens.ExpenseType)
                //Spent
                pin.subtitle = place.Expens.ExpenseDescription + " - \(Translations.sharedInstance.getPrompt4Key("TripLocations_Spent")): \((place.Expens.ExpenseValue*100).rounded()/100) \(place.Expens.CurrencyUsed)"
                self.mapTripLocations.addAnnotation(pin)
                pin.tag = getOrderForExpense(place.Expens)
                
                self.setVisibleRectToFitPlaces()
            }
            //self.mapTripLocations.reloadInputViews()
        default:
            break
//            let banner = NotificationBanner(title: "Error", subtitle: "Current Location cannot be retrieved" , style: .danger)
//            banner.duration = 5
//            banner.show()
        }
    }
    
    // MARK: ******************* Map View Delegates ********************
    func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
        let annotationIdentifier = "Identifier"
        var annotationView: MKAnnotationView?
        
        if let dequeuedAnnotationView = mapView.dequeueReusableAnnotationView(withIdentifier: annotationIdentifier) {
            annotationView = dequeuedAnnotationView
            annotationView?.annotation = annotation
        }
        else {
            annotationView = MKAnnotationView(annotation: annotation, reuseIdentifier: annotationIdentifier)
            annotationView?.rightCalloutAccessoryView = UIButton(type: .detailDisclosure)
        }
        
        if let annotationView = annotationView {
            
            annotationView.canShowCallout = true
           
            switch annotation.title!!.lowercased() {
            case Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_petrol").lowercased():
                annotationView.image = UIImage(imageLiteralResourceName: "MapPin_Petrol_32.png")
                let iconView = UIImageView(image: UIImage(imageLiteralResourceName: "MapPin_Petrol_32.png"))
                annotationView.leftCalloutAccessoryView = iconView
                //annotationView.calloutOffset = CGPoint(x: 0, y: 32);

            case Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_Tolls").lowercased():
                annotationView.image = UIImage(imageLiteralResourceName: "MapPin_Tolls2_32.png")
                let iconView = UIImageView(image: UIImage(imageLiteralResourceName: "MapPin_Tolls2_32.png"))
                annotationView.leftCalloutAccessoryView = iconView
                //annotationView.calloutOffset = CGPoint(x: 0, y: 32);

            case Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_accomodation").lowercased():
                annotationView.image = UIImage(imageLiteralResourceName: "MapPin_Accomodation_32.png")
                let iconView = UIImageView(image: UIImage(imageLiteralResourceName: "MapPin_Accomodation_32.png"))
                annotationView.leftCalloutAccessoryView = iconView
                //annotationView.calloutOffset = CGPoint(x: 0, y: 32);

            case Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_transport").lowercased():
                annotationView.image = UIImage(imageLiteralResourceName: "MapPin_Transport_32.png")
                let iconView = UIImageView(image: UIImage(imageLiteralResourceName: "MapPin_Transport_32.png"))
                annotationView.leftCalloutAccessoryView = iconView
                //annotationView.calloutOffset = CGPoint(x: 0, y: 32);

            case Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_food").lowercased():
                annotationView.image = UIImage(imageLiteralResourceName: "MapPin_Food_32.png")
                let iconView = UIImageView(image: UIImage(imageLiteralResourceName: "MapPin_Food_32.png"))
                annotationView.leftCalloutAccessoryView = iconView
                //annotationView.calloutOffset = CGPoint(x: 0, y: 32);
                
            case Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_others").lowercased():
                annotationView.image = UIImage(imageLiteralResourceName: "MapPin_Other_32.png")
                let iconView = UIImageView(image: UIImage(imageLiteralResourceName: "MapPin_Other_32.png"))
                annotationView.leftCalloutAccessoryView = iconView

            default:
                annotationView.image = UIImage(imageLiteralResourceName: "MapPin_User_32.png")
                let iconView = UIImageView(image: UIImage(imageLiteralResourceName: "MapPin_User_32.png"))
                annotationView.leftCalloutAccessoryView = iconView
                break
            }
        }
        return annotationView
    }

    func mapView(_ mapView: MKMapView, annotationView view: MKAnnotationView, calloutAccessoryControlTapped control: UIControl) {
        
        if let annotation = view.annotation as? CustomPointAnnotation {
            if(annotation.tag != -1) {
                let exp = _expenses[annotation.tag]
                //Date: / Location
                let banner = NotificationBanner(title: exp.ExpenseDescription, subtitle: "\(Translations.sharedInstance.getPrompt4Key("General_Date")) \(exp.ExpenseDate.today2StringNoTime()) - \(Translations.sharedInstance.getPrompt4Key("TripLocations_Location")): \(exp.Location1)" , style: .info)
                banner.duration = 5
                banner.show()
            }
        } else {
            if let annotation = view.annotation {
                //My Location
                let banner = NotificationBanner(title:Translations.sharedInstance.getPrompt4Key("TripLocations_MyLocation"), subtitle: "Lat: \(annotation.coordinate.latitude) - Long: \(annotation.coordinate.longitude)" , style: .info)
                banner.duration = 5
                banner.show()
            }
        }
        
    }
    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}

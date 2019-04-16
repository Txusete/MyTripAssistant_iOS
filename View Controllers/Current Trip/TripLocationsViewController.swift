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
        
       // getExpensesForTrip(trip)
        
        for expense in _expenses {
            if(expense.Location1.trimmingCharacters(in: .whitespacesAndNewlines) != "") {
                Config.sharedInstance.locationManager.getLocationForPlaceCalled(expense.Location1, andExpense: expense)
            }
            if(expense.Location2.trimmingCharacters(in: .whitespacesAndNewlines) != "") {
                Config.sharedInstance.locationManager.getLocationForPlaceCalled(expense.Location2, andExpense: expense)
            }
        }
        
//        Config.sharedInstance.locationManager.getLocationForPlaceCalled("wilhelmstr 5, 85302 gerolsbach, alemanya")
//        Config.sharedInstance.locationManager.getLocationForPlaceCalled("sant cugat del vallés, catalunya")
       // Config.sharedInstance.locationManager.getLocationForPlaceCalled("miamisburg, ohio")
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        Config.sharedInstance.locationManager.delegate = nil
    }
    // MARK: ******************* Calculations ********************
    func getExpensesForTrip(_ trip: Trip) {
        var bSuccess = false
        var strError = ""
        var dictExpenses = Dictionary<Int,[Any?]>()
        
        self._expenses.removeAll()
        
        (dictExpenses, bSuccess,strError) = SQLiteWrapper.sharedInstance.searchWithQuery("SELECT _rowid_, TripID, ExpenseType, ExpenseDescription, ExpenseDate, Comments, ImagePath, Location1, Location2, PricexLiter, OdometerStart, OdometerEnd, Value, Distance2Ignore FROM Expenses WHERE TripID = \(trip.ID) ORDER BY ExpenseDate ASC", forTypes: ["Int64","Int","String","String","Date","String","String","String","String","Double","Double","Double","Double","Double"])
        
        if(!bSuccess) {
            let banner = NotificationBanner(title: "Error occurred while retrieving Expenses", subtitle: strError , style: .warning)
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
                pin.title = Tools.toStringFromExpenseType(place.Expens.ExpenseType)
                pin.subtitle = place.Expens.ExpenseDescription + " - Spent: \((place.Expens.ExpenseValue*100).rounded()/100) \(Config.sharedInstance.currencyUnit)"
                self.mapTripLocations.addAnnotation(pin)
                pin.tag = getOrderForExpense(place.Expens)
                
                self.setVisibleRectToFitPlaces()
            }
            //self.mapTripLocations.reloadInputViews()
        default:
            let banner = NotificationBanner(title: "Error", subtitle: "Current Location cannot be retrieved" , style: .danger)
            banner.duration = 5
            banner.show()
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
            case "petrol":
                annotationView.image = UIImage(imageLiteralResourceName: "MapPin_Petrol_32.png")
                let iconView = UIImageView(image: UIImage(imageLiteralResourceName: "MapPin_Petrol_32.png"))
                annotationView.leftCalloutAccessoryView = iconView
                //annotationView.calloutOffset = CGPoint(x: 0, y: 32);

            case "tolls":
                annotationView.image = UIImage(imageLiteralResourceName: "MapPin_Tolls_32.png")
                let iconView = UIImageView(image: UIImage(imageLiteralResourceName: "MapPin_Tolls_32.png"))
                annotationView.leftCalloutAccessoryView = iconView
                //annotationView.calloutOffset = CGPoint(x: 0, y: 32);

            case "accomodation":
                annotationView.image = UIImage(imageLiteralResourceName: "MapPin_Accomodation_32.png")
                let iconView = UIImageView(image: UIImage(imageLiteralResourceName: "MapPin_Accomodation_32.png"))
                annotationView.leftCalloutAccessoryView = iconView
                //annotationView.calloutOffset = CGPoint(x: 0, y: 32);

            case "transport":
                annotationView.image = UIImage(imageLiteralResourceName: "MapPin_Transport_32.png")
                let iconView = UIImageView(image: UIImage(imageLiteralResourceName: "MapPin_Transport_32.png"))
                annotationView.leftCalloutAccessoryView = iconView
                //annotationView.calloutOffset = CGPoint(x: 0, y: 32);

            case "food":
                annotationView.image = UIImage(imageLiteralResourceName: "MapPin_Food_32.png")
                let iconView = UIImageView(image: UIImage(imageLiteralResourceName: "MapPin_Food_32.png"))
                annotationView.leftCalloutAccessoryView = iconView
                //annotationView.calloutOffset = CGPoint(x: 0, y: 32);

            default:
                annotationView.image = UIImage(imageLiteralResourceName: "MapPin_Other_32.png")
                let iconView = UIImageView(image: UIImage(imageLiteralResourceName: "MapPin_Other_32.png"))
                annotationView.leftCalloutAccessoryView = iconView
                //annotationView.calloutOffset = CGPoint(x: 0, y: 32);
            }
        }
        return annotationView
    }

    func mapView(_ mapView: MKMapView, annotationView view: MKAnnotationView, calloutAccessoryControlTapped control: UIControl) {
        
        if let annotation = view.annotation as? CustomPointAnnotation {
            let exp = _expenses[annotation.tag]
            
            let banner = NotificationBanner(title: exp.ExpenseDescription, subtitle: "Date: \(exp.ExpenseDate.today2StringNoTime()) - Location: \(exp.Location1)" , style: .info)
            banner.duration = 5
            banner.show()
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

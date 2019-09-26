//
//  Extensions.swift
//  Store Manager
//
//  Created by Txus C on 8/7/16.
//  Copyright © 2016 Avery Dennison. All rights reserved.
//

import Foundation
import UIKit

// MARK: *************************** EXTENSION STRING *********************
extension String
{
    /**
     Given a start postion and a length, returns a substring of itself
     - Parameter startIndex: 0 Based position of the start of the substring to return
     - Parameter length: Number of characters to return after the start position
     - Returns: Substring between the start position and the length
     */
    func subStringFromStartPosition(_ startPosition:Int, lenght length:Int) -> String
    {
        let newVal = self[self.index(self.startIndex, offsetBy: startPosition) ..< self.index(self.startIndex, offsetBy: startPosition+length)]
        
        return String(newVal)
    }
    
    /**
     We return true if the instance is a number, false otherwise
    */
    var isNumber: Bool {
        return !isEmpty && rangeOfCharacter(from: CharacterSet.decimalDigits.inverted) == nil
    }
    /**
     Removes the non numerical characters of the instance
    */
    var numbers: String {
        return String(describing: filter { String($0).rangeOfCharacter(from: CharacterSet(charactersIn: "0123456789.-")) != nil })
    }
    
    /**
     Given a string to search for, we return the position to the last occurrence of that text
     - Parameter text: Pattern to search
     - Returns: The position of the last occurrence of the searched pattern. -1 if not found
    */
    func lastOccurrenceOfString(_ text: String) -> Int
    {
        var index = -1
        for i in stride(from: self.count, to: -1, by: -1)
        {
            if(self[self.index(self.startIndex, offsetBy: i)...].contains(text))
            {
                index = i
                break
            }
        }
        
        return index
    }
    
    /**
     We insert a given string in a specified position of the instance
     - Parameters:
        - string: Text to insert
        - index: Position where we want o insert the given string
     - Returns: A new string with the inserted text
     */
    func insert(_ string:String,index:Int) -> String
    {
        return  String(self.prefix(index)) + string + String(self.suffix(self.count-index))
    }
    
    /**
     Given a character, we search for the number of appearances of that char within the instance.
     - Parameter character: Character that we want to search for
     - Returns: Number of appearances of the given char
    */
    func numberOfAppearancesOfChar(_ character: Character) -> Int
    {
        var appearances: Int = 0
        
        for i in 0 ..< self.count
        {
            if(self[self.index(self.startIndex, offsetBy: i)...].first == character)
            {
                appearances += 1
            }
        }
        
        return appearances
    }
    
    /**
     Given a string, we search for the number of appearances of that string within the instance.
     - Parameter string: String that we want to search for
     - Returns: Number of appearances of the given string
     */
    func numberOfAppearancesOfString(_ string: String) -> Int
    {
        return self.components(separatedBy: string).count-1
    }
    
    /*
     We want to fill at the start of a string (left) a given template until a maximum lenght
     Parameters:
        - template: String to use as a template
        - totalWidht: Maximum with of the string to wich we need to pad (including the template and the current value of the instance)
     Returns: String with as many occurrences as needed of the given template on the left of the instance to reach the maximum widht
    */
    func PadLeftWithString(_ template:String, totalWidth: Int) -> String
    {
        let toPad = totalWidth - self.count
        if toPad < 1
        {
            return self
        }
        return "".padding(toLength: toPad, withPad: template, startingAt: 0) + self
    }
}

// MARK: *************************** EXTENSION Date *********************
extension Date
{
    /**
     Hour component of the current Date/Time
     */
    func hour() -> Int
    {
        //Get Hour
        let calendar = Calendar.current
        let components = (calendar as NSCalendar).components(.hour, from: self)
        let hour = components.hour
        
        //Return Hour
        return hour!
    }
    
    /**
     Minute component of the current Date/Time
     */
    func minute() -> Int
    {
        //Get Minute
        let calendar = Calendar.current
        let components = (calendar as NSCalendar).components(.minute, from: self)
        let minute = components.minute
        
        //Return Minute
        return minute!
    }
    
    /**
     Second component of the current Date/Time
     */
    func second() -> Int
    {
        //Get Second
        let calendar = Calendar.current
        let components = (calendar as NSCalendar).components(.second, from: self)
        let second = components.second
        
        //Return Second
        return second!
    }
    /**
     NanoSecond component of the current Date/Time
     */
    func nanosecond() -> Int
    {
        //Get NanoSecond
        let calendar = Calendar.current
        let components = (calendar as NSCalendar).components(.nanosecond, from: self)
        let second = components.nanosecond
        
        //Return nanoSecond
        return second!
    }
    
    /**
     Time component of the current Date/Time
     */
    func toShortTimeString() -> String
    {
        //Get Short Time String
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        let timeString = formatter.string(from: self)
        
        //Return Short Time String
        return timeString
    }
    
    /**
     Year component of the current Date/Time
     */
    func year() -> Int
    {
        let calendar = Calendar.current
        let components = (calendar as NSCalendar).components(.year, from: self)
        let year = components.year
        
        return year!
    }
    
    /**
     Month component of the current Date/Time
     */
    func month() -> Int
    {
        let calendar = Calendar.current
        let components = (calendar as NSCalendar).components(.month, from: self)
        let month = components.month
        
        return month!
    }
    
    /**
     Day component of the current Date/Time
     */
    func day() -> Int
    {
        let calendar = Calendar.current
        let components = (calendar as NSCalendar).components(.day, from: self)
        let day = components.day
        
        return day!
    }
    
    /**
     Date component of the current Date/Time
     */
    func toShortDateString() -> String
    {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        let dateString = formatter.string(from: self)
        
        return dateString
    }
    
    /**
     Date component of the current Date/Time
     */
    func toLongDateString() -> String
    {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .none
        let dateString = formatter.string(from: self)
        
        return dateString
    }
    
    /**
     Date and Time component of the current Date/Time
     */
    func toShortDateTimeString() -> String
    {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        let dateTimeString = formatter.string(from: self)
        
        return dateTimeString
    }

    func startOfMonth() -> Date {
        return Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: Calendar.current.startOfDay(for: self)))!
    }
    
    func endOfMonth() -> Date {
        return Calendar.current.date(byAdding: DateComponents(month: 1, day: -1), to: self.startOfMonth())!
    }
    ///We print the date in the format yyyy-MM-dd HH:mm:ss.000
    func dateToFormattedString() -> String
    {
        return String(format: "%04d-%02d-%02d %02d:%02d:%02d.000", self.year(),self.month(),self.day(),self.hour(),self.minute(),self.second())
    }
    ///We print the date in the format dd/MM/yyyy
    func today2StringNoTime() -> String
    {
        return String(format: "%02d/%02d/%04d", self.day(),self.month(),self.year())
    }
    ///We print the date in the format yyyy-MM-dd
    func today2StringNoTime2() -> String
    {
        return String(format: "%04d-%02d-%02d", self.year(),self.month(),self.day())
    }
    
    ///We return a date set to the passed arguments (in the form or dd/MM/yyyy)
    func fromCompos(date:String) -> Date? {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat =  "dd/MM/yyyy"
        return dateFormatter.date(from: date)
    }
    ///We return a date set to the passed arguments (in the form or yyyy-MM-dd)
    func fromCompos2(date:String) -> Date? {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat =  "yyyy-MM-dd"
        return dateFormatter.date(from: date)
    }
}
// MARK: *************************** EXTENSION UIIMAGE *********************
extension UIImage
{
    func resizeWithPercent(percentage: CGFloat) -> UIImage?
    {
        let imageView = UIImageView(frame: CGRect(origin: .zero, size: CGSize(width: size.width * percentage, height: size.height * percentage)))
        imageView.contentMode = .scaleAspectFit
        imageView.image = self
        UIGraphicsBeginImageContextWithOptions(imageView.bounds.size, false, scale)
        guard let context = UIGraphicsGetCurrentContext() else { return nil }
        imageView.layer.render(in: context)
        guard let result = UIGraphicsGetImageFromCurrentImageContext() else { return nil }
        UIGraphicsEndImageContext()
        return result
    }
    func resizeWithWidth(width: CGFloat) -> UIImage?
    {
        let imageView = UIImageView(frame: CGRect(origin: .zero, size: CGSize(width: width, height: CGFloat(ceil(width/size.width * size.height)))))
        imageView.contentMode = .scaleAspectFit
        imageView.image = self
        UIGraphicsBeginImageContextWithOptions(imageView.bounds.size, false, scale)
        guard let context = UIGraphicsGetCurrentContext() else { return nil }
        imageView.layer.render(in: context)
        guard let result = UIGraphicsGetImageFromCurrentImageContext() else { return nil }
        UIGraphicsEndImageContext()
        return result
    }
    
    func resizeImageWith(newSize: CGSize) -> UIImage {
        
        let horizontalRatio = newSize.width / size.width
        let verticalRatio = newSize.height / size.height
        
        let ratio = max(horizontalRatio, verticalRatio)
        let newSize = CGSize(width: size.width * ratio, height: size.height * ratio)
        UIGraphicsBeginImageContextWithOptions(newSize, true, 0)
        draw(in: CGRect(origin: CGPoint(x: 0, y: 0), size: newSize))
        let newImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return newImage!
    }

}

// MARK: *************************** EXTENSION UIVIEWCONTROLLER *********************
extension UIViewController {
    class func displaySpinner(onView : UIView) -> UIView {
        let spinnerView = UIView.init(frame: onView.bounds)
        spinnerView.backgroundColor = UIColor.init(red: 0.5, green: 0.5, blue: 0.5, alpha: 0.5)
        let ai = UIActivityIndicatorView.init(style: .gray)
        ai.startAnimating()
        ai.center = spinnerView.center
        
        DispatchQueue.main.async {
            spinnerView.addSubview(ai)
            onView.addSubview(spinnerView)
        }
        
        return spinnerView
    }
    
    class func removeSpinner(spinner :UIView) {
        DispatchQueue.main.async {
            spinner.removeFromSuperview()
        }
    }
}

extension UITraitCollection {
    
    var isIpad: Bool {
        return horizontalSizeClass == .regular && verticalSizeClass == .regular
    }
    
    var isIphoneLandscape: Bool {
        return verticalSizeClass == .compact
    }
    
    var isIphonePortrait: Bool {
        return horizontalSizeClass == .compact && verticalSizeClass == .regular
    }
    
    var isIphone: Bool {
        return isIphoneLandscape || isIphonePortrait
    }
}

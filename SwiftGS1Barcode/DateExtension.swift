//
//  DateExtension.swift
//  SwiftGS1Barcode
//
//  Created by Toni Hoffmann on 26.06.17.
//  Copyright © 2017 Toni Hoffmann. All rights reserved.
//

import Foundation

extension Date{
    /** Wrapper function to create a date based on a year, month and day */
    static func from(year: Int?, month: Int?, day: Int?)->Date{
        // Setting paramters to component
        var dateComponents = DateComponents()
        dateComponents.year = year
        dateComponents.month = month
        dateComponents.day = day
        
        // Create date from components
        // Always gregorian, the calendar of the user might count the years differently (e.g. buddhist)
        let someDateTime = Calendar(identifier: .gregorian).date(from: dateComponents)
        // Return Date
        return someDateTime! as Date
    }
    
    /**
     GS1 dates only contain two digits for the year. The century is chosen so that the year
     is at most 49 years in the past or 50 years in the future (GS1 General Specifications, 7.12)
     */
    static func fullYear(fromTwoDigits year: Int, currentYear: Int = Calendar(identifier: .gregorian).component(.year, from: Date()))->Int{
        let fullYear = currentYear - currentYear % 100 + year
        let difference = year - currentYear % 100
        if difference >= 51 {
            return fullYear - 100
        }
        if difference <= -50 {
            return fullYear + 100
        }
        return fullYear
    }
}

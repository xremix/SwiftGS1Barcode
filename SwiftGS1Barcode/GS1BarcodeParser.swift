//
//  BarcodeParser.swift
//  SwiftGS1Barcode
//
//  Created by Toni Hoffmann on 26.06.17.
//  Copyright © 2017 Toni Hoffmann. All rights reserved.
//

import Foundation

public class GS1BarcodeParser: NSObject {
    /** Set to true to prints debug information to console */
    static var printDebugOutput = false
    
    /**
     Takes a data String,removed the GS1 Value and AI and returns the modified String
     - returns:
     Modified String without the AI and it's value
     */
    static func reduce(data: String?, by ai: GS1ApplicationIdentifier)->String?{
        if data == nil{
            return data
        }
        
        var length = (ai.rawValue?.count ?? 0) + (ai.identifier.count)
        
        if ai.type == .NumericDouble{
            length += 1
        }
        if ai.identifier == "391" || ai.identifier == "393" {
            length += 3
        }
        if ai.dynamicLength && data!.count > length{
            length += 1
        }
    
        return data!.substring(from: length)
    }
    
    /** Parses and sets the data of the AI, based on it's  identifier */
    static func parseGS1ApplicationIdentifier(_ ai: GS1ApplicationIdentifier, data: String) throws{
        if printDebugOutput{
            print("Parsing application identifier with identifier \(ai.identifier) of type \(String(describing: ai.type?.description))")
        }
        if data.count == 0{
            throw GS1BarcodeErrors.ParseError.emptyData
        }
        if !data.startsWith(ai.identifier){
            throw GS1BarcodeErrors.ParseError.dataDoesNotStartWithAIIdentifier(data: data)
        }
        
        // Get Pure Data by removing the identifier
        var aiData = data
        aiData = aiData.substring(from: ai.identifier.count)
        
        if ai.type == .NumericDouble{
            // The digit after the identifier defines the number of decimal places. It is missing if the barcode was cut off
            guard let indicator = aiData.first, let decimalPlaces = Int(String(indicator)) else{
                throw GS1BarcodeErrors.ParseError.notEnoughData
            }
            ai.decimalPlaces = decimalPlaces
            aiData = aiData.substring(from: 1)
            if ai.identifier == "391" || ai.identifier == "393" {
                if aiData.count < 3{
                    throw GS1BarcodeErrors.ParseError.notEnoughData
                }
                ai.isoCurrencyCode = aiData.substring(to: 3)
                aiData = aiData.substring(from: 3)
            }
        }
        
        // Cut data by Group Seperator, if dynamic length item and has a GS.
        if ai.dynamicLength && aiData.index(of: "\u{1D}") != nil {
            let toi = aiData.index(of: "\u{1D}")
            let to = aiData.distance(from: aiData.startIndex, to: toi ?? aiData.startIndex)
            
            aiData = aiData.substring(to: to)
        }
        // Cut to Max Length, if aiData still longer after the previous cutting.
        if aiData.count > ai.maxLength{
            aiData = aiData.substring(to: ai.maxLength)
        }
        
        // Set original value to the value of the content
        ai.rawValue = aiData
        
        // Parsing aiData, based on the ai Type
        if ai.type == GS1ApplicationIdentifierType.Date{ // Check if type is a date type and if there are 6 more chars available
            // Parsing the next 6 chars to a Date
            if aiData.count >= 6{
                let year = Int(aiData.substring(to: 2)).map{ Date.fullYear(fromTwoDigits: $0) }
                let month = Int(aiData.substring(2, length: 2))
                let day = Int(aiData.substring(4, length: 2))
                if let year = year, let month = month, let day = day, (1...12).contains(month) {
                    // The day before the first of the next month
                    let lastDayOfMonth = Date.from(year: year, month: month + 1, day: 0)
                    let date = Date.from(year: year, month: month, day: day)
                    if day == 0 {
                        // GS1: Day 00 stands for the last day of the month
                        ai.dateValue = lastDayOfMonth
                    }else if day > 0 && date <= lastDayOfMonth {
                        // Dates that don't exist (e.g. February 30th) stay nil
                        ai.dateValue = date
                    }
                }
            }
        }else if ai.type == GS1ApplicationIdentifierType.Numeric{ // Parsing value to Integer
            ai.intValue = Int(aiData)
        }else if ai.type == GS1ApplicationIdentifierType.NumericDouble{
            
            ai.rawValue = aiData
            
            ai.doubleValue = Double(aiData)
            
            if ai.doubleValue != nil{
                ai.doubleValue = ai.doubleValue! / pow(10, Double(ai.decimalPlaces ?? 0))
            }
        }else{ // Taking the data left and just putting it into the string value. Expecting that type is not Date and no Numeric. If it is date but not enough chars there, it would still put the content into the string
            ai.stringValue = aiData
        }
    }
}

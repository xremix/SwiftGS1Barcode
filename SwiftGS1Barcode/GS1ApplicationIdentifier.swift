//
//  GS1ApplicationIdentifier.swift
//  SwiftGS1Barcode
//
//  Created by Toni Hoffmann on 26.06.17.
//  Copyright © 2017 Toni Hoffmann. All rights reserved.
//

import Foundation

public enum GS1ApplicationIdentifierType: String{
    case AlphaNumeric
    case Numeric
    case NumericDouble
    case Date
    var description: String{
        return self.rawValue
    }
}

public class GS1ApplicationIdentifier: NSObject{
    /** Barcode Parser will search for this identifier and will */
    public var identifier: String
    /** Maximum length. The value can be smaller if there are not enough characters available or if dynamic length is active (and a GS character is available) */
    public var maxLength: Int
    /** Seperates by the next GS-character */
    public var dynamicLength: Bool = false
    
    public var type: GS1ApplicationIdentifierType?
    
    /** The original data from the AI. This will always been set to the content that was trying to be parsed. If Date / Int parsing failed it will still pout the content in there */
    public var rawValue: String?
    /** This will be set by the Barcode parser, if type is Date */
    public var dateValue: Date?
    /** This will be set by the Barcode parser, if type is Numeric */
    public var intValue: Int?
    /** This will be set by the Barcode parser, if type is NumericDouble */
    public var doubleValue: Double?
    public var isoCurrencyCode: String?
    /** This will be set by the Barcode parser, if type is AlphaNumeric */
    public var stringValue: String?
    
    public var decimalPlaces: Int?
    
    /** Initiates a GS1 AI with a maximum length */
    public init(_ identifier: String, length: Int){
        self.identifier = identifier
        self.maxLength = length
    }
    
    /** Initiates a GS1 AI with a maximum length and a type */
    public convenience init(_ identifier: String, length: Int, type: GS1ApplicationIdentifierType){
        self.init(identifier, length: length)
        self.type = type
    }
    
    /** Initiates a GS1 AI with a maximum length and dynamic length and a type. The dynamic length is always stronger than the maximum length */
    public convenience init(_ identifier: String, length: Int, type: GS1ApplicationIdentifierType, dynamicLength: Bool){
        self.init(identifier, length: length, type: type)
        self.dynamicLength = dynamicLength
    }
    
    /** Initiates a GS1 AI of type date */
    public convenience init(dateIdentifier identifier: String){
        // Defaults the max length to 6 and sets default type to Date
        self.init(identifier, length: 6, type: .Date)
    }
    
    /** Removes all parsed values */
    func resetValues(){
        rawValue = nil
        dateValue = nil
        intValue = nil
        doubleValue = nil
        isoCurrencyCode = nil
        stringValue = nil
        decimalPlaces = nil
    }
    
    public var readableValue: String{
        get{
            if self.type == GS1ApplicationIdentifierType.AlphaNumeric{
                return self.stringValue ?? ""
            }
            if self.type == GS1ApplicationIdentifierType.NumericDouble{
                if self.doubleValue == nil {
                    return ""
                }
                return String(self.doubleValue!)
            }
            if self.type == GS1ApplicationIdentifierType.Numeric{
                if self.intValue == nil {
                    return ""
                }
                return String(self.intValue!)
            }
            if self.type == GS1ApplicationIdentifierType.Date{
                if self.dateValue == nil {
                    return ""
                }
                let formatter = DateFormatter()
                formatter.dateStyle = .short
                return formatter.string(for: self.dateValue!)!
            }
            return self.rawValue ?? ""
        }
    }
    
    public var readableIdentifierLocalizationKey: String {
        if identifier == "00" { return "Serial Shipping Container Code" }
        else if identifier == "01" { return "GTIN" }
        else if identifier == "02" { return "GTIN of contained Trade Items" }
        else if identifier == "10" { return "Lot Number" }
        else if identifier == "11" { return "Production Date" }
        else if identifier == "12" { return "Due Date" }
        else if identifier == "13" { return "Packaging Date" }
        else if identifier == "15" { return "Best Before Date" }
        else if identifier == "16" { return "Sell By Date" }
        else if identifier == "17" { return "Expiration Date" }
        else if identifier == "20" { return "Product Variant" }
        else if identifier == "21" { return "Serial Number" }
        else if identifier == "22" { return "Consumer Product Variant" }
        else if identifier == "30" { return "Count of Items" }
        else if identifier == "37" { return "Number of Units Contained" }
        else if identifier == "310" { return "Product Weight in KG" }
        else if identifier == "311" { return "Length in Meters" }
        else if identifier == "312" { return "Width in Meters" }
        else if identifier == "313" { return "Height in Meters" }
        else if identifier == "314" { return "Area in Square Meters" }
        else if identifier == "315" { return "Net Volume in Liters" }
        else if identifier == "316" { return "Net Volume in Cubic Meters" }
        else if identifier == "320" { return "Net Weight in Pounds" }
        else if identifier == "330" { return "Gross Weight in KG" }
        else if identifier == "340" { return "Gross Weight in Pounds" }
        else if identifier == "23n" { return "Lot Number of N" }
        else if identifier == "240" { return "Additional Product Identification" }
        else if identifier == "241" { return "Customer Part Number" }
        else if identifier == "242" { return "Made to Order Variation Number" }
        else if identifier == "250" { return "Secondary Serial Number" }
        else if identifier == "251" { return "Reference to Source Entity" }
        else if identifier == "390" { return "Amount Payable" }
        else if identifier == "391" { return "Amount Payable and ISO Currency" }
        else if identifier == "392" { return "Price - Single Monetary Area" }
        else if identifier == "393" { return "Price and ISO" }
        else if identifier == "394" { return "Percentage Discount" }
        else if identifier == "395" { return "Price per UOM" }
        else if identifier == "400" { return "Order Number of Customer" }
        else if identifier == "401" { return "Consignment Number" }
        else if identifier == "402" { return "Shipment Identification Number" }
        else if identifier == "403" { return "Routing Code" }
        else if identifier == "410" { return "Ship To Location GLN" }
        else if identifier == "411" { return "Bill To GLN" }
        else if identifier == "412" { return "Purchase From GLN" }
        else if identifier == "413" { return "Ship For Location GLN" }
        else if identifier == "414" { return "Physical Location GLN" }
        else if identifier == "415" { return "Pay To GLN" }
        else if identifier == "416" { return "Production or Service Location GLN" }
        else if identifier == "417" { return "Party GLN" }
        else if identifier == "420" { return "Ship To Postal Code" }
        else if identifier == "421" { return "Ship To Postal Code with Country" }
        else if identifier == "422" { return "Country of Origin" }
        else if identifier == "423" { return "Countries of Initial Processing" }
        else if identifier == "424" { return "Country of Processing" }
        else if identifier == "425" { return "Countries of Disassembly" }
        else if identifier == "426" { return "Country of Full Processing" }
        else if identifier == "427" { return "Origin Subdivision" }
        else if identifier == "7003" { return "Expiration Date and Time" }
        else if identifier == "710" { return "NHRN PZN" }
        else if identifier == "711" { return "NHRN CIP" }
        else if identifier == "712" { return "NHRN CN" }
        else if identifier == "713" { return "NHRN DRN" }
        else if identifier == "714" { return "NHRN AIM" }
        else if identifier == "715" { return "NHRN NDC" }
        else if identifier == "716" { return "NHRN AIC" }
        else if identifier == "717" { return "NHRN SRN" }
        else if identifier == "90" { return "Information Mutually Agreed" }
        else if identifier == "8200" { return "Extended Packaging URL" }
        else if identifier == "03" { return "Made to Order GTIN" }
        else if identifier == "4330" { return "Maximum Temperature in Fahrenheit" }
        else if identifier == "4331" { return "Maximum Temperature in Celsius" }
        else if identifier == "4332" { return "Minimum Temperature in Fahrenheit" }
        else if identifier == "4333" { return "Minimum Temperature in Celsius" }
        else if identifier == "7011" { return "Test By Date and Time" }
        else if identifier == "7041" { return "UFRGT Unit Type" }
        else if identifier == "7230" { return "Certification Reference 1" }
        else if identifier == "7231" { return "Certification Reference 2" }
        else if identifier == "7232" { return "Certification Reference 3" }
        else if identifier == "7233" { return "Certification Reference 4" }
        else if identifier == "7234" { return "Certification Reference 5" }
        else if identifier == "7235" { return "Certification Reference 6" }
        else if identifier == "7236" { return "Certification Reference 7" }
        else if identifier == "7237" { return "Certification Reference 8" }
        else if identifier == "7238" { return "Certification Reference 9" }
        else if identifier == "7239" { return "Certification Reference 10" }
        else if identifier == "7241" { return "AIDC Media Type" }
        else if identifier == "7242" { return "Version Control Number" }
        else if identifier == "7250" { return "Date of Birth" }
        else if identifier == "7251" { return "Date of Birth with Time" }
        else if identifier == "7252" { return "Biological Sex" }
        else if identifier == "7253" { return "Family Name" }
        else if identifier == "7254" { return "Given Name" }
        else if identifier == "7255" { return "Name Suffix" }
        else if identifier == "7256" { return "Full Name" }
        else if identifier == "7257" { return "Personal Address" }
        else if identifier == "7258" { return "Birth Sequence" }
        else if identifier == "7259" { return "Baby Given Name" }
        else if identifier == "8014" { return "Manufacturer's Unique Device Identifier" }
        else if identifier == "8040" { return "IMEI" }
        else if identifier == "8041" { return "IMEI 2" }
        else if identifier == "8042" { return "eSIM Identifier" }
        else if identifier == "8043" { return "pSIM Identifier" }
        else if identifier == "235" { return "Third Party Controlled Serial Number" }
        else if identifier == "243" { return "Packaging Component Number" }
        else if identifier == "253" { return "GDTI" }
        else if identifier == "254" { return "GLN Extension Component" }
        else if identifier == "255" { return "Global Coupon Number" }
        else if identifier == "321" { return "Length in Inches" }
        else if identifier == "322" { return "Length in Feet" }
        else if identifier == "323" { return "Length in Yards" }
        else if identifier == "324" { return "Width in Inches" }
        else if identifier == "325" { return "Width in Feet" }
        else if identifier == "326" { return "Width in Yards" }
        else if identifier == "327" { return "Height in Inches" }
        else if identifier == "328" { return "Height in Feet" }
        else if identifier == "329" { return "Height in Yards" }
        else if identifier == "331" { return "Logistic Length in Meters" }
        else if identifier == "332" { return "Logistic Width in Meters" }
        else if identifier == "333" { return "Logistic Height in Meters" }
        else if identifier == "334" { return "Logistic Area in Square Meters" }
        else if identifier == "335" { return "Logistic Volume in Liters" }
        else if identifier == "336" { return "Logistic Volume in Cubic Meters" }
        else if identifier == "337" { return "Kilograms per Square Meter" }
        else if identifier == "341" { return "Logistic Length in Inches" }
        else if identifier == "342" { return "Logistic Length in Feet" }
        else if identifier == "343" { return "Logistic Length in Yards" }
        else if identifier == "344" { return "Logistic Width in Inches" }
        else if identifier == "345" { return "Logistic Width in Feet" }
        else if identifier == "346" { return "Logistic Width in Yards" }
        else if identifier == "347" { return "Logistic Height in Inches" }
        else if identifier == "348" { return "Logistic Height in Feet" }
        else if identifier == "349" { return "Logistic Height in Yards" }
        else if identifier == "350" { return "Area in Square Inches" }
        else if identifier == "351" { return "Area in Square Feet" }
        else if identifier == "352" { return "Area in Square Yards" }
        else if identifier == "353" { return "Logistic Area in Square Inches" }
        else if identifier == "354" { return "Logistic Area in Square Feet" }
        else if identifier == "355" { return "Logistic Area in Square Yards" }
        else if identifier == "356" { return "Net Weight in Troy Ounces" }
        else if identifier == "357" { return "Net Weight in Ounces" }
        else if identifier == "360" { return "Net Volume in Quarts" }
        else if identifier == "361" { return "Net Volume in Gallons" }
        else if identifier == "362" { return "Logistic Volume in Quarts" }
        else if identifier == "363" { return "Logistic Volume in Gallons" }
        else if identifier == "364" { return "Net Volume in Cubic Inches" }
        else if identifier == "365" { return "Net Volume in Cubic Feet" }
        else if identifier == "366" { return "Net Volume in Cubic Yards" }
        else if identifier == "367" { return "Logistic Volume in Cubic Inches" }
        else if identifier == "368" { return "Logistic Volume in Cubic Feet" }
        else if identifier == "369" { return "Logistic Volume in Cubic Yards" }
        else if identifier == "4300" { return "Ship To Company Name" }
        else if identifier == "4301" { return "Ship To Contact Name" }
        else if identifier == "4302" { return "Ship To Address Line 1" }
        else if identifier == "4303" { return "Ship To Address Line 2" }
        else if identifier == "4304" { return "Ship To Suburb" }
        else if identifier == "4305" { return "Ship To Locality" }
        else if identifier == "4306" { return "Ship To Region" }
        else if identifier == "4307" { return "Ship To Country Code" }
        else if identifier == "4308" { return "Ship To Telephone Number" }
        else if identifier == "4309" { return "Ship To Geo Location" }
        else if identifier == "4310" { return "Return To Company Name" }
        else if identifier == "4311" { return "Return To Contact Name" }
        else if identifier == "4312" { return "Return To Address Line 1" }
        else if identifier == "4313" { return "Return To Address Line 2" }
        else if identifier == "4314" { return "Return To Suburb" }
        else if identifier == "4315" { return "Return To Locality" }
        else if identifier == "4316" { return "Return To Region" }
        else if identifier == "4317" { return "Return To Country Code" }
        else if identifier == "4318" { return "Return To Postal Code" }
        else if identifier == "4319" { return "Return To Telephone Number" }
        else if identifier == "4320" { return "Service Code Description" }
        else if identifier == "4321" { return "Dangerous Goods Flag" }
        else if identifier == "4322" { return "Authority To Leave Flag" }
        else if identifier == "4323" { return "Signature Required Flag" }
        else if identifier == "4324" { return "Not Before Delivery Date and Time" }
        else if identifier == "4325" { return "Not After Delivery Date and Time" }
        else if identifier == "4326" { return "Release Date" }
        else if identifier == "7001" { return "NATO Stock Number" }
        else if identifier == "7002" { return "Meat Carcass and Cuts Classification" }
        else if identifier == "7004" { return "Active Potency" }
        else if identifier == "7005" { return "Catch Area" }
        else if identifier == "7006" { return "First Freeze Date" }
        else if identifier == "7007" { return "Harvest Date" }
        else if identifier == "7008" { return "Species for Fishery Purposes" }
        else if identifier == "7009" { return "Fishing Gear Type" }
        else if identifier == "7010" { return "Production Method" }
        else if identifier == "7020" { return "Refurbishment Lot ID" }
        else if identifier == "7021" { return "Functional Status" }
        else if identifier == "7022" { return "Revision Status" }
        else if identifier == "7023" { return "GIAI of Assembly" }
        else if identifier == "7030" { return "Processor Approval 0" }
        else if identifier == "7031" { return "Processor Approval 1" }
        else if identifier == "7032" { return "Processor Approval 2" }
        else if identifier == "7033" { return "Processor Approval 3" }
        else if identifier == "7034" { return "Processor Approval 4" }
        else if identifier == "7035" { return "Processor Approval 5" }
        else if identifier == "7036" { return "Processor Approval 6" }
        else if identifier == "7037" { return "Processor Approval 7" }
        else if identifier == "7038" { return "Processor Approval 8" }
        else if identifier == "7039" { return "Processor Approval 9" }
        else if identifier == "7040" { return "UIC with Extension" }
        else if identifier == "7240" { return "Protocol Identifier" }
        else if identifier == "8001" { return "Roll Products" }
        else if identifier == "8002" { return "Cellular Mobile Telephone Identifier" }
        else if identifier == "8003" { return "GRAI" }
        else if identifier == "8004" { return "GIAI" }
        else if identifier == "8005" { return "Price per Unit of Measure" }
        else if identifier == "8006" { return "ITIP" }
        else if identifier == "8007" { return "IBAN" }
        else if identifier == "8008" { return "Production Date and Time" }
        else if identifier == "8009" { return "Optically Readable Sensor Indicator" }
        else if identifier == "8010" { return "Component / Part Identifier" }
        else if identifier == "8011" { return "Component / Part Identifier Serial Number" }
        else if identifier == "8012" { return "Software Version" }
        else if identifier == "8013" { return "Global Model Number" }
        else if identifier == "8017" { return "GSRN Provider" }
        else if identifier == "8018" { return "GSRN Recipient" }
        else if identifier == "8019" { return "Service Relation Instance Number" }
        else if identifier == "8020" { return "Payment Slip Reference Number" }
        else if identifier == "8026" { return "ITIP of Contained Trade Items" }
        else if identifier == "8030" { return "Digital Signature" }
        else if identifier == "8110" { return "Coupon Code Identification North America" }
        else if identifier == "8111" { return "Loyalty Points" }
        else if identifier == "8112" { return "Paperless Coupon Code North America" }
        else if identifier == "91" { return "Company Internal Information 1" }
        else if identifier == "92" { return "Company Internal Information 2" }
        else if identifier == "93" { return "Company Internal Information 3" }
        else if identifier == "94" { return "Company Internal Information 4" }
        else if identifier == "95" { return "Company Internal Information 5" }
        else if identifier == "96" { return "Company Internal Information 6" }
        else if identifier == "97" { return "Company Internal Information 7" }
        else if identifier == "98" { return "Company Internal Information 8" }
        else if identifier == "99" { return "Company Internal Information 9" }
        else { return identifier }
    }

    // Think about moving this logic to GS1 Barcode
    /** Get a readable localized string to display in the user interface */
    public var readableIdentifier: String{
        get{
            let localizationKey = readableIdentifierLocalizationKey
            return Bundle.main.localizedString(forKey: localizationKey, value: localizationKey, table: nil)
        }
    }
}

//
//  GS1BarcodeAdvancedTests.swift
//  SwiftGS1Barcode
//
//  Created by Toni Hoffmann on 27.06.17.
//  Copyright © 2017 Toni Hoffmann. All rights reserved.
//

import XCTest


@testable import SwiftGS1Barcode

class GS1BarcodeAdvancedTests: GS1BarcodeParserXCTestCase {
    
    // Parse Tests
    func testParseLater(){
        let gs1BarcodeText = "01101234670417243002\u{1D}1721103110S123456"
        let barcode = GS1Barcode()
        barcode.raw = gs1BarcodeText
        do{
            _ = try barcode.parse()
        }catch{
            XCTFail("Catch")
        }
        XCTAssert(try barcode.validate())
    }
    
    func testParseLaterWithBarcodeButThrowsError(){
        let barcode = GS1Barcode(raw: "abc")
        do{
            _ = try barcode.parse()
            XCTFail("Catch")
        }catch let error as GS1BarcodeErrors.ParseError{
            XCTAssertEqual(error.localizedDescription, GS1BarcodeErrors.ParseError.didNotFoundApplicationIdentifier.localizedDescription)
        }catch{
            XCTFail("Catch")
        }
        XCTAssertThrowsError(try barcode.validate()){ error in
            XCTAssertEqual(error as! GS1BarcodeErrors.ValidationError, GS1BarcodeErrors.ValidationError.unallowedCharacter)
        }
    }
    
    // Tests Try Parse
    func testTryParseLaterWithNilBarcode(){
        let barcode = GS1Barcode()
        XCTAssert(barcode.tryParse())
         XCTAssertThrowsError(try barcode.validate()){ error in
                   XCTAssertEqual(error as! GS1BarcodeErrors.ValidationError, GS1BarcodeErrors.ValidationError.barcodeNil)
               }
    }
    
    func testTryParseLaterWithBarcode(){
        let barcode = GS1Barcode(raw: "01101234670417243002\u{1D}1721103110S123456")
        XCTAssert(barcode.tryParse())
        XCTAssert(try barcode.validate())
    }
    
    func testTryParseLaterWithBarcodeButThrowsError(){
        let barcode = GS1Barcode(raw: "abc")
        XCTAssertFalse(barcode.tryParse())
         XCTAssertThrowsError(try barcode.validate()){ error in
                   XCTAssertEqual(error as! GS1BarcodeErrors.ValidationError, GS1BarcodeErrors.ValidationError.unallowedCharacter)
               }
    }
    
    // Tests Add Application Identifier
    func testAddApplicationIdentifier(){
        let gs1BarcodeText = "90HelloWorld\u{1D}01101234670417243002\u{1D}1721103110S123456"
        let barcode = GS1Barcode()
        barcode.applicationIdentifiers["custom1"] = GS1ApplicationIdentifier("90", length: 30, type: .AlphaNumeric, dynamicLength: true)
        barcode.raw = gs1BarcodeText
        do{
            _ = try barcode.parse()
        }catch{
            XCTFail("Catch")
        }
        print(barcode.applicationIdentifiers["custom1"]!.stringValue!)
        
        XCTAssert(try barcode.validate())
        XCTAssertEqual(barcode.applicationIdentifiers["custom1"]!.stringValue, "HelloWorld")
        
    }
    
    func testCustomApplicationIdentifier(){
        let barcode = GS1Barcode(raw: "90HelloWorld\u{1D}91WorldHello\u{1D}01101234670417243002\u{1D}1721103110S123456", customApplicationIdentifiers: [
            "custom1": GS1ApplicationIdentifier("90", length: 30, type: .AlphaNumeric, dynamicLength: true),
            "custom2": GS1ApplicationIdentifier("91", length: 30, type: .AlphaNumeric, dynamicLength: true)
            ])
        XCTAssertNotNil(barcode.applicationIdentifiers["custom1"])
        XCTAssertNotNil(barcode.applicationIdentifiers["custom2"])
        
        
        XCTAssert(try barcode.validate())
        XCTAssertEqual(barcode.applicationIdentifiers["custom1"]!.stringValue, "HelloWorld")
        XCTAssertEqual(barcode.applicationIdentifiers["custom2"]!.stringValue, "WorldHello")
    }    
    
    func testUserExample(){
        // (01)03608419025705(21)000000961845
        let barcode = GS1Barcode(raw: "010360841902570521000000961845")
        
        XCTAssert(try barcode.validate())
        XCTAssertEqual(barcode.gtin, "03608419025705")
        XCTAssertEqual(barcode.serialNumber, "000000961845")
    }
    
    func testValidationWithDigits(){
        let barcode = GS1Barcode(raw: "010360841902570521000000961845")
        XCTAssert(try barcode.validate())
    }
    
    func testValidationWithDigitsWords(){
        let barcode = GS1Barcode(raw: "01101234670417241011aBS123")
        XCTAssert(try barcode.validate())
    }
    
    func testValidationWithSeperators(){
        let barcode = GS1Barcode(raw: "01101234670417243002\u{1D}1721103110S123456")
        XCTAssert(try barcode.validate())
    }
    
    func testValidationWithDash(){
        let barcode = GS1Barcode(raw: "0112345678900104\u{1D}110809061002\u{1D}21027-32")
        XCTAssert(try barcode.validate())
    }
    
    func testValidationFailCharAtBegin(){
        let barcode = GS1Barcode(raw: "a0112345678900104\u{1D}110809061002\u{1D}21027-32")
        XCTAssertThrowsError(try barcode.validate()){ error in
            XCTAssertEqual(error as! GS1BarcodeErrors.ValidationError, GS1BarcodeErrors.ValidationError.unallowedCharacter)
        }
    }
    
    func testValidationFailNil(){
        var barcode = GS1Barcode()
        XCTAssertThrowsError(try barcode.validate()){ error in
            XCTAssertEqual(error as! GS1BarcodeErrors.ValidationError, GS1BarcodeErrors.ValidationError.barcodeNil)
        }
        
        // Second test
        barcode = GS1Barcode(raw: "")
        barcode.raw = nil
        XCTAssertThrowsError(try barcode.validate()){ error in
            XCTAssertEqual(error as! GS1BarcodeErrors.ValidationError, GS1BarcodeErrors.ValidationError.barcodeNil)
        }
    }
    
    func testValidationFailEmpty(){
        let barcode = GS1Barcode(raw: "")
        XCTAssertThrowsError(try barcode.validate()){ error in
            XCTAssertEqual(error as! GS1BarcodeErrors.ValidationError, GS1BarcodeErrors.ValidationError.barcodeEmpty)
        }
    }
    
    func testValidationFailUnallowedCharacter(){
        let barcode = GS1Barcode(raw: "01$2345678900101\u{1D}110809061002\u{1D}21027-32")
        XCTAssertThrowsError(try barcode.validate()){ error in
            XCTAssertEqual(error as! GS1BarcodeErrors.ValidationError, GS1BarcodeErrors.ValidationError.unallowedCharacter)
        }
    }
    
    func testValidationWithParseUnsuccessful(){
        // 11 is a valid date, 88 is not a GS1 application identifier
        let barcode = GS1Barcode(raw: "11230815883495876548390958748930598")
        XCTAssertThrowsError(try barcode.validate()){ error in
            XCTAssertEqual(error as! GS1BarcodeErrors.ValidationError, GS1BarcodeErrors.ValidationError.parseUnsucessfull)
        }
    }
    
    // MARK: Incomplete barcodes
    func testIncompleteBarcodesDoNotCrash(){
        for raw in ["310", "390", "391", "3912", "3912EU", "393", "3932E", "310A123456", "0112345678901231310"]{
            let barcode = GS1Barcode(raw: raw)
            XCTAssertThrowsError(try barcode.validate(), "\(raw) should not be valid"){ error in
                XCTAssertEqual(error as? GS1BarcodeErrors.ValidationError, .parseUnsucessfull)
            }
        }
    }
    
    /** Cuts the data of every identifier at every position. A scanner could return any of them */
    func testTruncatedDataDoesNotCrash(){
        for ai in GS1Barcode().applicationIdentifiers.values{
            let raw = ai.identifier + "2EUR123\u{1D}10LOT"
            for length in ai.identifier.count...raw.count{
                let data = String(raw.prefix(length))
                if (try? GS1BarcodeParser.parseGS1ApplicationIdentifier(ai, data: data)) != nil{
                    XCTAssertNotNil(GS1BarcodeParser.reduce(data: data, by: ai))
                }
            }
        }
    }
    
    func testParseAgainRemovesOldValues(){
        let barcode = GS1Barcode(raw: "10LOT1\u{1D}17251130")
        barcode.raw = "21SERIAL"
        XCTAssertNoThrow(try barcode.parse())
        XCTAssertNil(barcode.lotNumber)
        XCTAssertNil(barcode.expirationDate)
        XCTAssertEqual(barcode.serialNumber, "SERIAL")
        XCTAssertEqual(barcode.filledApplicationIdentifiers.count, 1)
    }
    
    func testValidationAllowsGS1CharacterSet(){
        for character in "!\"%&'()*+,-./:;<=>?_#" {
            XCTAssertNoThrow(try GS1Barcode(raw: "10A\(character)B").validate(), "\(character) should be allowed")
        }
        for character in "$[]^`{|}~ €" {
            XCTAssertThrowsError(try GS1Barcode(raw: "10A\(character)B").validate(), "\(character) should not be allowed")
        }
        XCTAssertNoThrow(try GS1Barcode(raw: "8200https://example.com/a?b=1").validate())
    }
    
    // MARK: Content validation
    private func assertInvalid(_ raw: String, _ expected: GS1BarcodeErrors.ValidationError, line: UInt = #line){
        XCTAssertThrowsError(try GS1Barcode(raw: raw).validate(), raw, line: line){ error in
            XCTAssertEqual(error as? GS1BarcodeErrors.ValidationError, expected, line: line)
        }
    }
    
    func testValidationCheckDigit(){
        XCTAssertNoThrow(try GS1Barcode(raw: "0112345678901231").validate())
        assertInvalid("0112345678901234", .invalidCheckDigit(identifier: "01"))
        assertInvalid("00123456789012345678", .invalidCheckDigit(identifier: "00"))
        assertInvalid("4101234567890123", .invalidCheckDigit(identifier: "410"))
        assertInvalid("2531234567890123ABC", .invalidCheckDigit(identifier: "253"))
    }
    
    func testValidationLength(){
        assertInvalid("011234", .invalidLength(identifier: "01"))
        assertInvalid("1725", .invalidLength(identifier: "17"))
        assertInvalid("2531234", .invalidLength(identifier: "253"))
        assertInvalid("10", .invalidLength(identifier: "10"))
    }
    
    func testValidationOnlyDigits(){
        assertInvalid("01ABCDEFGHIJKLMN", .invalidValue(identifier: "01"))
        assertInvalid("30AB", .invalidValue(identifier: "30"))
        assertInvalid("310212A456", .invalidValue(identifier: "310"))
    }
    
    func testValidationErrorsReturnsAllErrors(){
        // Wrong check digit, month 13 and letters in the count
        XCTAssertEqual(GS1Barcode(raw: "01123456789012341725134530AB").validationErrors, [
            .invalidCheckDigit(identifier: "01"), .invalidValue(identifier: "17"), .invalidValue(identifier: "30")
        ])
        // General errors are returned together with the errors of the content
        XCTAssertEqual(GS1Barcode(raw: "011234567890123410A$B\u{1D}88").validationErrors, [
            .unallowedCharacter, .parseUnsucessfull, .invalidCheckDigit(identifier: "01")
        ])
        // Two errors in the same application identifier
        XCTAssertEqual(GS1Barcode(raw: "0112A").validationErrors, [
            .invalidLength(identifier: "01"), .invalidValue(identifier: "01")
        ])
    }
    
    func testValidationErrorsWithoutFollowUpErrors(){
        XCTAssertEqual(GS1Barcode(raw: "011234").validationErrors, [.invalidLength(identifier: "01")])
        XCTAssertEqual(GS1Barcode(raw: "1725").validationErrors, [.invalidLength(identifier: "17")])
        XCTAssertEqual(GS1Barcode(raw: "01ABCDEFGHIJKLMN").validationErrors, [.invalidValue(identifier: "01")])
        XCTAssertEqual(GS1Barcode(raw: "2531234").validationErrors, [.invalidLength(identifier: "253")])
        XCTAssertEqual(GS1Barcode().validationErrors, [.barcodeNil])
        XCTAssertEqual(GS1Barcode(raw: "").validationErrors, [.barcodeEmpty])
        XCTAssertEqual(GS1Barcode(raw: "0112345678901231").validationErrors, [])
    }
    
    func testValidationDate(){
        for raw in ["17251345", "17250001", "17250230", "17250431"]{
            assertInvalid(raw, .invalidValue(identifier: "17"))
            XCTAssertNil(GS1Barcode(raw: raw).expirationDate)
        }
        XCTAssertNoThrow(try GS1Barcode(raw: "17240229").validate())
    }
    
    /** Custom application identifiers define their own rules, even if they replace a built-in one */
    func testValidationIgnoresCustomApplicationIdentifiers(){
        let barcode = GS1Barcode(raw: "01ABC", customApplicationIdentifiers: ["custom": GS1ApplicationIdentifier("01", length: 14, type: .AlphaNumeric)])
        XCTAssertNoThrow(try barcode.validate())
    }
    
    func testSymbologyIdentifier(){
        for prefix in ["]C1", "]e0", "]d2", "]Q3", "]J1", "]d2\u{1D}"]{
            let raw = prefix + "011234567890123110LOT\u{1D}21SERIAL"
            let barcode = GS1Barcode(raw: raw)
            XCTAssertNoThrow(try barcode.validate(), prefix)
            XCTAssertEqual(barcode.gtin, "12345678901231")
            XCTAssertEqual(barcode.lotNumber, "LOT")
            XCTAssertEqual(barcode.serialNumber, "SERIAL")
            XCTAssertEqual(barcode.raw, raw)
        }
        // Not a GS1 barcode (plain DataMatrix)
        assertInvalid("]d1011234567890123110LOT", .unallowedCharacter)
        assertInvalid("]d2", .unallowedCharacter)
    }
    
    func testSeparatorAtTheEnd(){
        for raw in ["0112345678901231\u{1D}", "0112345678901231\u{1D}\u{1D}", "0112345678901231" + "10LOT\u{1D}"]{
            let barcode = GS1Barcode(raw: raw)
            XCTAssertNoThrow(try barcode.validate())
            XCTAssertEqual(barcode.gtin, "12345678901231")
        }
        // A separator alone is not a barcode
        assertInvalid("\u{1D}", .unallowedCharacter)
    }
}

//
//  GS1AdditionalApplicationIdentifierTests.swift
//  SwiftGS1BarcodeTests
//

import XCTest
@testable import SwiftGS1Barcode

class GS1AdditionalApplicationIdentifierTests: GS1BarcodeParserXCTestCase {

    /** key, identifier, raw barcode, readable name, kind (S = String, N = Int, D = Double, T = Date), expected value */
    let cases: [(String, String, String, String, String, String)] = [
            ("thirdPartyControlledSerialNumber", "235", "235ABC12345", "Third Party Controlled Serial Number", "S", "ABC12345"),
            ("packagingComponentNumber", "243", "243ABC12345", "Packaging Component Number", "S", "ABC12345"),
            ("globalDocumentTypeIdentifier", "253", "2531234567890128ABC", "GDTI", "S", "1234567890128ABC"),
            ("glnExtensionComponent", "254", "254ABC12345", "GLN Extension Component", "S", "ABC12345"),
            ("globalCouponNumber", "255", "255123456789012812345", "Global Coupon Number", "S", "123456789012812345"),
            ("lengthInInches", "321", "3211123456", "Length in Inches", "D", "12345.6"),
            ("lengthInFeet", "322", "3221123456", "Length in Feet", "D", "12345.6"),
            ("lengthInYards", "323", "3231123456", "Length in Yards", "D", "12345.6"),
            ("widthInInches", "324", "3241123456", "Width in Inches", "D", "12345.6"),
            ("widthInFeet", "325", "3251123456", "Width in Feet", "D", "12345.6"),
            ("widthInYards", "326", "3261123456", "Width in Yards", "D", "12345.6"),
            ("heightInInches", "327", "3271123456", "Height in Inches", "D", "12345.6"),
            ("heightInFeet", "328", "3281123456", "Height in Feet", "D", "12345.6"),
            ("heightInYards", "329", "3291123456", "Height in Yards", "D", "12345.6"),
            ("logisticLengthInMeters", "331", "3311123456", "Logistic Length in Meters", "D", "12345.6"),
            ("logisticWidthInMeters", "332", "3321123456", "Logistic Width in Meters", "D", "12345.6"),
            ("logisticHeightInMeters", "333", "3331123456", "Logistic Height in Meters", "D", "12345.6"),
            ("logisticAreaInSquareMeters", "334", "3341123456", "Logistic Area in Square Meters", "D", "12345.6"),
            ("logisticVolumeInLiters", "335", "3351123456", "Logistic Volume in Liters", "D", "12345.6"),
            ("logisticVolumeInCubicMeters", "336", "3361123456", "Logistic Volume in Cubic Meters", "D", "12345.6"),
            ("kilogramsPerSquareMeter", "337", "3371123456", "Kilograms per Square Meter", "D", "12345.6"),
            ("logisticLengthInInches", "341", "3411123456", "Logistic Length in Inches", "D", "12345.6"),
            ("logisticLengthInFeet", "342", "3421123456", "Logistic Length in Feet", "D", "12345.6"),
            ("logisticLengthInYards", "343", "3431123456", "Logistic Length in Yards", "D", "12345.6"),
            ("logisticWidthInInches", "344", "3441123456", "Logistic Width in Inches", "D", "12345.6"),
            ("logisticWidthInFeet", "345", "3451123456", "Logistic Width in Feet", "D", "12345.6"),
            ("logisticWidthInYards", "346", "3461123456", "Logistic Width in Yards", "D", "12345.6"),
            ("logisticHeightInInches", "347", "3471123456", "Logistic Height in Inches", "D", "12345.6"),
            ("logisticHeightInFeet", "348", "3481123456", "Logistic Height in Feet", "D", "12345.6"),
            ("logisticHeightInYards", "349", "3491123456", "Logistic Height in Yards", "D", "12345.6"),
            ("areaInSquareInches", "350", "3501123456", "Area in Square Inches", "D", "12345.6"),
            ("areaInSquareFeet", "351", "3511123456", "Area in Square Feet", "D", "12345.6"),
            ("areaInSquareYards", "352", "3521123456", "Area in Square Yards", "D", "12345.6"),
            ("logisticAreaInSquareInches", "353", "3531123456", "Logistic Area in Square Inches", "D", "12345.6"),
            ("logisticAreaInSquareFeet", "354", "3541123456", "Logistic Area in Square Feet", "D", "12345.6"),
            ("logisticAreaInSquareYards", "355", "3551123456", "Logistic Area in Square Yards", "D", "12345.6"),
            ("netWeightInTroyOunces", "356", "3561123456", "Net Weight in Troy Ounces", "D", "12345.6"),
            ("netWeightInOunces", "357", "3571123456", "Net Weight in Ounces", "D", "12345.6"),
            ("netVolumeInQuarts", "360", "3601123456", "Net Volume in Quarts", "D", "12345.6"),
            ("netVolumeInGallons", "361", "3611123456", "Net Volume in Gallons", "D", "12345.6"),
            ("logisticVolumeInQuarts", "362", "3621123456", "Logistic Volume in Quarts", "D", "12345.6"),
            ("logisticVolumeInGallons", "363", "3631123456", "Logistic Volume in Gallons", "D", "12345.6"),
            ("netVolumeInCubicInches", "364", "3641123456", "Net Volume in Cubic Inches", "D", "12345.6"),
            ("netVolumeInCubicFeet", "365", "3651123456", "Net Volume in Cubic Feet", "D", "12345.6"),
            ("netVolumeInCubicYards", "366", "3661123456", "Net Volume in Cubic Yards", "D", "12345.6"),
            ("logisticVolumeInCubicInches", "367", "3671123456", "Logistic Volume in Cubic Inches", "D", "12345.6"),
            ("logisticVolumeInCubicFeet", "368", "3681123456", "Logistic Volume in Cubic Feet", "D", "12345.6"),
            ("logisticVolumeInCubicYards", "369", "3691123456", "Logistic Volume in Cubic Yards", "D", "12345.6"),
            ("shipToCompanyName", "4300", "4300ABC12345", "Ship To Company Name", "S", "ABC12345"),
            ("shipToContactName", "4301", "4301ABC12345", "Ship To Contact Name", "S", "ABC12345"),
            ("shipToAddressLine1", "4302", "4302ABC12345", "Ship To Address Line 1", "S", "ABC12345"),
            ("shipToAddressLine2", "4303", "4303ABC12345", "Ship To Address Line 2", "S", "ABC12345"),
            ("shipToSuburb", "4304", "4304ABC12345", "Ship To Suburb", "S", "ABC12345"),
            ("shipToLocality", "4305", "4305ABC12345", "Ship To Locality", "S", "ABC12345"),
            ("shipToRegion", "4306", "4306ABC12345", "Ship To Region", "S", "ABC12345"),
            ("shipToCountryCode", "4307", "430712", "Ship To Country Code", "S", "12"),
            ("shipToTelephoneNumber", "4308", "4308ABC12345", "Ship To Telephone Number", "S", "ABC12345"),
            ("shipToGeoLocation", "4309", "430912345678901234567890", "Ship To Geo Location", "S", "12345678901234567890"),
            ("returnToCompanyName", "4310", "4310ABC12345", "Return To Company Name", "S", "ABC12345"),
            ("returnToContactName", "4311", "4311ABC12345", "Return To Contact Name", "S", "ABC12345"),
            ("returnToAddressLine1", "4312", "4312ABC12345", "Return To Address Line 1", "S", "ABC12345"),
            ("returnToAddressLine2", "4313", "4313ABC12345", "Return To Address Line 2", "S", "ABC12345"),
            ("returnToSuburb", "4314", "4314ABC12345", "Return To Suburb", "S", "ABC12345"),
            ("returnToLocality", "4315", "4315ABC12345", "Return To Locality", "S", "ABC12345"),
            ("returnToRegion", "4316", "4316ABC12345", "Return To Region", "S", "ABC12345"),
            ("returnToCountryCode", "4317", "431712", "Return To Country Code", "S", "12"),
            ("returnToPostalCode", "4318", "4318ABC12345", "Return To Postal Code", "S", "ABC12345"),
            ("returnToTelephoneNumber", "4319", "4319ABC12345", "Return To Telephone Number", "S", "ABC12345"),
            ("serviceCodeDescription", "4320", "4320ABC12345", "Service Code Description", "S", "ABC12345"),
            ("dangerousGoodsFlag", "4321", "43211", "Dangerous Goods Flag", "N", "1"),
            ("authorityToLeaveFlag", "4322", "43221", "Authority To Leave Flag", "N", "1"),
            ("signatureRequiredFlag", "4323", "43231", "Signature Required Flag", "N", "1"),
            ("notBeforeDeliveryDateTime", "4324", "43241234567890", "Not Before Delivery Date and Time", "S", "1234567890"),
            ("notAfterDeliveryDateTime", "4325", "43251234567890", "Not After Delivery Date and Time", "S", "1234567890"),
            ("releaseDate", "4326", "4326230815", "Release Date", "T", "20230815"),
            ("nsnNatoStockNumber", "7001", "70011234567890123", "NATO Stock Number", "S", "1234567890123"),
            ("meatCarcassCuts", "7002", "7002ABC12345", "Meat Carcass and Cuts Classification", "S", "ABC12345"),
            ("activePotency", "7004", "70041234", "Active Potency", "N", "1234"),
            ("catchArea", "7005", "7005ABC12345", "Catch Area", "S", "ABC12345"),
            ("firstFreezeDate", "7006", "7006230815", "First Freeze Date", "T", "20230815"),
            ("harvestDate", "7007", "7007230815230816", "Harvest Date", "S", "230815230816"),
            ("speciesForFisheryPurposes", "7008", "7008ABC", "Species for Fishery Purposes", "S", "ABC"),
            ("fishingGearType", "7009", "7009ABC12345", "Fishing Gear Type", "S", "ABC12345"),
            ("productionMethod", "7010", "7010AB", "Production Method", "S", "AB"),
            ("refurbishmentLotID", "7020", "7020ABC12345", "Refurbishment Lot ID", "S", "ABC12345"),
            ("functionalStatus", "7021", "7021ABC12345", "Functional Status", "S", "ABC12345"),
            ("revisionStatus", "7022", "7022ABC12345", "Revision Status", "S", "ABC12345"),
            ("giaiOfAssembly", "7023", "7023ABC12345", "GIAI of Assembly", "S", "ABC12345"),
            ("processorApproval0", "7030", "7030ABC12345", "Processor Approval 0", "S", "ABC12345"),
            ("processorApproval1", "7031", "7031ABC12345", "Processor Approval 1", "S", "ABC12345"),
            ("processorApproval2", "7032", "7032ABC12345", "Processor Approval 2", "S", "ABC12345"),
            ("processorApproval3", "7033", "7033ABC12345", "Processor Approval 3", "S", "ABC12345"),
            ("processorApproval4", "7034", "7034ABC12345", "Processor Approval 4", "S", "ABC12345"),
            ("processorApproval5", "7035", "7035ABC12345", "Processor Approval 5", "S", "ABC12345"),
            ("processorApproval6", "7036", "7036ABC12345", "Processor Approval 6", "S", "ABC12345"),
            ("processorApproval7", "7037", "7037ABC12345", "Processor Approval 7", "S", "ABC12345"),
            ("processorApproval8", "7038", "7038ABC12345", "Processor Approval 8", "S", "ABC12345"),
            ("processorApproval9", "7039", "7039ABC12345", "Processor Approval 9", "S", "ABC12345"),
            ("uicWithExtension", "7040", "70401234", "UIC with Extension", "S", "1234"),
            ("protocolIdentifier", "7240", "7240ABC12345", "Protocol Identifier", "S", "ABC12345"),
            ("rollProducts", "8001", "800112345678901234", "Roll Products", "S", "12345678901234"),
            ("cellularMobileTelephoneIdentifier", "8002", "8002ABC12345", "Cellular Mobile Telephone Identifier", "S", "ABC12345"),
            ("globalReturnableAssetIdentifier", "8003", "800301234567890128ABC", "GRAI", "S", "01234567890128ABC"),
            ("globalIndividualAssetIdentifier", "8004", "8004ABC12345", "GIAI", "S", "ABC12345"),
            ("pricePerUnitOfMeasure", "8005", "8005123456", "Price per Unit of Measure", "N", "123456"),
            ("itip", "8006", "8006123456789012310102", "ITIP", "S", "123456789012310102"),
            ("iban", "8007", "8007ABC12345", "IBAN", "S", "ABC12345"),
            ("productionDateAndTime", "8008", "8008230815123059", "Production Date and Time", "S", "230815123059"),
            ("opticallyReadableSensorIndicator", "8009", "8009ABC12345", "Optically Readable Sensor Indicator", "S", "ABC12345"),
            ("componentPartIdentifier", "8010", "8010ABC12345", "Component / Part Identifier", "S", "ABC12345"),
            ("componentPartIdentifierSerialNumber", "8011", "80111234567890", "Component / Part Identifier Serial Number", "N", "1234567890"),
            ("softwareVersion", "8012", "8012ABC12345", "Software Version", "S", "ABC12345"),
            ("globalModelNumber", "8013", "8013ABC12345", "Global Model Number", "S", "ABC12345"),
            ("gsrnProvider", "8017", "8017123456789012345675", "GSRN Provider", "S", "123456789012345675"),
            ("gsrnRecipient", "8018", "8018123456789012345675", "GSRN Recipient", "S", "123456789012345675"),
            ("serviceRelationInstanceNumber", "8019", "80191234567890", "Service Relation Instance Number", "N", "1234567890"),
            ("paymentSlipReferenceNumber", "8020", "8020ABC12345", "Payment Slip Reference Number", "S", "ABC12345"),
            ("itipOfContainedTradeItems", "8026", "8026123456789012310102", "ITIP of Contained Trade Items", "S", "123456789012310102"),
            ("digitalSignature", "8030", "8030ABC12345", "Digital Signature", "S", "ABC12345"),
            ("couponCodeNorthAmerica", "8110", "8110ABC12345", "Coupon Code Identification North America", "S", "ABC12345"),
            ("loyaltyPoints", "8111", "81111234", "Loyalty Points", "N", "1234"),
            ("paperlessCouponCodeNorthAmerica", "8112", "8112ABC12345", "Paperless Coupon Code North America", "S", "ABC12345"),
            ("companyInternalInformation1", "91", "91ABC12345", "Company Internal Information 1", "S", "ABC12345"),
            ("companyInternalInformation2", "92", "92ABC12345", "Company Internal Information 2", "S", "ABC12345"),
            ("companyInternalInformation3", "93", "93ABC12345", "Company Internal Information 3", "S", "ABC12345"),
            ("companyInternalInformation4", "94", "94ABC12345", "Company Internal Information 4", "S", "ABC12345"),
            ("companyInternalInformation5", "95", "95ABC12345", "Company Internal Information 5", "S", "ABC12345"),
            ("companyInternalInformation6", "96", "96ABC12345", "Company Internal Information 6", "S", "ABC12345"),
            ("companyInternalInformation7", "97", "97ABC12345", "Company Internal Information 7", "S", "ABC12345"),
            ("companyInternalInformation8", "98", "98ABC12345", "Company Internal Information 8", "S", "ABC12345"),
            ("companyInternalInformation9", "99", "99ABC12345", "Company Internal Information 9", "S", "ABC12345"),
            ("madeToOrderGTIN", "03", "0312345678901231", "Made to Order GTIN", "S", "12345678901231"),
            ("maxTemperatureFahrenheit", "4330", "4330012345-", "Maximum Temperature in Fahrenheit", "S", "012345-"),
            ("maxTemperatureCelsius", "4331", "4331012345-", "Maximum Temperature in Celsius", "S", "012345-"),
            ("minTemperatureFahrenheit", "4332", "4332012345-", "Minimum Temperature in Fahrenheit", "S", "012345-"),
            ("minTemperatureCelsius", "4333", "4333012345-", "Minimum Temperature in Celsius", "S", "012345-"),
            ("testByDateTime", "7011", "70112308151230", "Test By Date and Time", "S", "2308151230"),
            ("ufrgtUnitType", "7041", "7041PAL", "UFRGT Unit Type", "S", "PAL"),
            ("certificationReference1", "7230", "7230EUORG123", "Certification Reference 1", "S", "EUORG123"),
            ("certificationReference2", "7231", "7231EUORG123", "Certification Reference 2", "S", "EUORG123"),
            ("certificationReference3", "7232", "7232EUORG123", "Certification Reference 3", "S", "EUORG123"),
            ("certificationReference4", "7233", "7233EUORG123", "Certification Reference 4", "S", "EUORG123"),
            ("certificationReference5", "7234", "7234EUORG123", "Certification Reference 5", "S", "EUORG123"),
            ("certificationReference6", "7235", "7235EUORG123", "Certification Reference 6", "S", "EUORG123"),
            ("certificationReference7", "7236", "7236EUORG123", "Certification Reference 7", "S", "EUORG123"),
            ("certificationReference8", "7237", "7237EUORG123", "Certification Reference 8", "S", "EUORG123"),
            ("certificationReference9", "7238", "7238EUORG123", "Certification Reference 9", "S", "EUORG123"),
            ("certificationReference10", "7239", "7239EUORG123", "Certification Reference 10", "S", "EUORG123"),
            ("aidcMediaType", "7241", "724112", "AIDC Media Type", "S", "12"),
            ("versionControlNumber", "7242", "7242V1234", "Version Control Number", "S", "V1234"),
            ("dateOfBirth", "7250", "725019900131", "Date of Birth", "S", "19900131"),
            ("dateOfBirthWithTime", "7251", "7251199001311230", "Date of Birth with Time", "S", "199001311230"),
            ("biologicalSex", "7252", "72522", "Biological Sex", "N", "2"),
            ("familyName", "7253", "7253Miller", "Family Name", "S", "Miller"),
            ("givenName", "7254", "7254Anna", "Given Name", "S", "Anna"),
            ("nameSuffix", "7255", "7255Jr", "Name Suffix", "S", "Jr"),
            ("fullName", "7256", "7256AnnaMiller", "Full Name", "S", "AnnaMiller"),
            ("personalAddress", "7257", "7257MainStreet1", "Personal Address", "S", "MainStreet1"),
            ("birthSequence", "7258", "72581/2", "Birth Sequence", "S", "1/2"),
            ("babyGivenName", "7259", "7259Lena", "Baby Given Name", "S", "Lena"),
            ("manufacturersUniqueDeviceIdentifier", "8014", "8014MUDI12345", "Manufacturer's Unique Device Identifier", "S", "MUDI12345"),
            ("imei", "8040", "8040123456789012345", "IMEI", "S", "123456789012345"),
            ("imei2", "8041", "8041123456789012345", "IMEI 2", "S", "123456789012345"),
            ("esimIdentifier", "8042", "804212345678901234567890123456789012", "eSIM Identifier", "S", "12345678901234567890123456789012"),
            ("psimIdentifier", "8043", "8043123456789012345678", "pSIM Identifier", "S", "123456789012345678"),
    ]

    func testAllNewIdentifiersAreParsed(){
        for (key, identifier, raw, _, kind, expected) in cases {
            let barcode = GS1Barcode(raw: raw)
            XCTAssertNoThrow(try barcode.validate(), "Failed to validate AI \(identifier)")
            guard let ai = barcode.applicationIdentifiers[key] else {
                XCTFail("AI \(key) is not registered")
                continue
            }
            XCTAssertEqual(ai.identifier, identifier)
            XCTAssertNotNil(ai.rawValue, "AI \(identifier) was not parsed")
            switch kind {
            case "D": XCTAssertEqual(ai.doubleValue, Double(expected), "Wrong value for AI \(identifier)")
            case "N": XCTAssertEqual(ai.intValue, Int(expected), "Wrong value for AI \(identifier)")
            case "T":
                let c = Calendar.current.dateComponents([.year, .month, .day], from: ai.dateValue ?? Date(timeIntervalSince1970: 0))
                XCTAssertEqual(String(format: "%04d%02d%02d", c.year!, c.month!, c.day!), expected, "Wrong date for AI \(identifier)")
            default: XCTAssertEqual(ai.stringValue, expected, "Wrong value for AI \(identifier)")
            }
            // Only this AI should have been filled
            XCTAssertEqual(barcode.filledApplicationIdentifiers.count, 1, "Unexpected additional AI parsed for \(identifier)")
        }
    }

    func testReadableNamesOfNewIdentifiers(){
        for (_, identifier, _, name, _, _) in cases {
            let ai = GS1ApplicationIdentifier(identifier, length: 1)
            XCTAssertEqual(ai.readableIdentifierLocalizationKey, name, "Unexpected name for AI \(identifier)")
        }
        XCTAssertEqual(GS1ApplicationIdentifier("8200", length: 1).readableIdentifierLocalizationKey, "Extended Packaging URL")
    }

    func testIdentifiersAreUnique(){
        let barcode = GS1Barcode()
        let identifiers = barcode.applicationIdentifiers.values.map{ $0.identifier }
        XCTAssertEqual(identifiers.count, Set(identifiers).count)
    }

    func testGettersOfNewIdentifiers(){
        let barcode = GS1Barcode(raw: "3211123456\u{1D}4300ACME\u{1D}7006230815\u{1D}8004ASSET42\u{1D}81110042\u{1D}91internal")
        XCTAssertNoThrow(try barcode.validate())
        XCTAssertEqual(barcode.lengthInInches, 12345.6)
        XCTAssertEqual(barcode.shipToCompanyName, "ACME")
        XCTAssertNotNil(barcode.firstFreezeDate)
        XCTAssertEqual(barcode.globalIndividualAssetIdentifier, "ASSET42")
        XCTAssertEqual(barcode.loyaltyPoints, 42)
        XCTAssertEqual(barcode.companyInternalInformation1, "internal")
    }

    func testCombinedWithKnownIdentifiers(){
        let barcode = GS1Barcode(raw: "0110123467041724\u{1D}800301234567890128ASSET\u{1D}10LOT1")
        XCTAssertNoThrow(try barcode.validate())
        XCTAssertEqual(barcode.gtin, "10123467041724")
        XCTAssertEqual(barcode.globalReturnableAssetIdentifier, "01234567890128ASSET")
        XCTAssertEqual(barcode.lotNumber, "LOT1")
    }
}

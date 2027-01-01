//
//  GS1Barcode.swift
//  SwiftGS1Barcode
//
//  Created by Toni Hoffmann on 26.06.17.
//  Copyright © 2017 Toni Hoffmann. All rights reserved.
//

import Foundation

public class GS1Barcode: NSObject, Barcode {
    /** RAW Data of the barcode in a string */
    public var raw: String?
    /** Stores if the last parsing was successfull */
    private var lastParseSuccessfull: Bool = false
    
    // TODO move values to a enum
    /** Dictionary containing all supported application identifiers */
    public var applicationIdentifiers: [String: GS1ApplicationIdentifier] = [
        "serialShippingContainerCode": GS1ApplicationIdentifier("00", length: 18, type: .AlphaNumeric),
        "gtin": GS1ApplicationIdentifier("01", length: 14, type: .AlphaNumeric),
        "gtinOfContainedTradeItems": GS1ApplicationIdentifier("02", length: 14, type: .AlphaNumeric),
        // N2+X..20 (FNC1)
        "lotNumber": GS1ApplicationIdentifier("10", length: 20, type: .AlphaNumeric, dynamicLength: true),
        "productionDate": GS1ApplicationIdentifier(dateIdentifier: "11"),
        "dueDate": GS1ApplicationIdentifier(dateIdentifier: "12"),
        "packagingDate": GS1ApplicationIdentifier(dateIdentifier: "13"),
        "bestBeforeDate": GS1ApplicationIdentifier(dateIdentifier: "15"),
        "sellByDate": GS1ApplicationIdentifier(dateIdentifier: "16"),
        "expirationDate": GS1ApplicationIdentifier(dateIdentifier: "17"),
        "productVariant": GS1ApplicationIdentifier("20", length: 2, type: .AlphaNumeric),
        "serialNumber": GS1ApplicationIdentifier("21", length: 20, type: .AlphaNumeric, dynamicLength: true),
        "consumerProductVariant": GS1ApplicationIdentifier("22", length:20, type: .AlphaNumeric, dynamicLength:true),
        "countOfItems": GS1ApplicationIdentifier("30", length: 8, type: .Numeric, dynamicLength: true),
        "numberOfUnitsContained": GS1ApplicationIdentifier("37", length:8, type: .AlphaNumeric, dynamicLength:true),
        // 310n
        "productWeightInKg": GS1ApplicationIdentifier("310", length: 6, type: .NumericDouble),
        // 330n
        "grossWeightInKg": GS1ApplicationIdentifier("330", length: 6, type: .NumericDouble),
        // 311n-316n
        "lengthInMeters": GS1ApplicationIdentifier("311", length: 6, type: .NumericDouble),
        "widthInMeters": GS1ApplicationIdentifier("312", length: 6, type: .NumericDouble),
        "heightInMeters": GS1ApplicationIdentifier("313", length: 6, type: .NumericDouble),
        "areaInSquareMeters": GS1ApplicationIdentifier("314", length: 6, type: .NumericDouble),
        "netVolumeInLiters": GS1ApplicationIdentifier("315", length: 6, type: .NumericDouble),
        "netVolumeInCubicMeters": GS1ApplicationIdentifier("316", length: 6, type: .NumericDouble),
        // 320n and 340n
        "netWeightInPounds": GS1ApplicationIdentifier("320", length: 6, type: .NumericDouble),
        "grossWeightInPounds": GS1ApplicationIdentifier("340", length: 6, type: .NumericDouble),
        // 240 N3+X..30
        "additionalProductIdentification": GS1ApplicationIdentifier("240", length:30, type: .AlphaNumeric, dynamicLength:true),
        "customerPartNumber": GS1ApplicationIdentifier("241", length:30, type: .AlphaNumeric, dynamicLength:true),
        "madeToOrderVariationNumber": GS1ApplicationIdentifier("242", length:6, type: .AlphaNumeric, dynamicLength:true),
        "secondarySerialNumber": GS1ApplicationIdentifier("250", length:30, type: .AlphaNumeric, dynamicLength:true),
        "referenceToSourceEntity": GS1ApplicationIdentifier("251", length:30, type: .AlphaNumeric, dynamicLength:true),
        // 392n
        "priceSingleMonetaryArea": GS1ApplicationIdentifier("392", length:15, type: .NumericDouble, dynamicLength:true),
        // 393n
        "priceAndISO": GS1ApplicationIdentifier("393", length: 15, type: .NumericDouble, dynamicLength: true),
        // 395n
        "pricePerUOM": GS1ApplicationIdentifier("395", length:6, type: .NumericDouble),
        // 390n, 391n and 394n
        "amountPayable": GS1ApplicationIdentifier("390", length: 15, type: .NumericDouble, dynamicLength: true),
        "amountPayableWithISO": GS1ApplicationIdentifier("391", length: 15, type: .NumericDouble, dynamicLength: true),
        "percentageDiscount": GS1ApplicationIdentifier("394", length: 4, type: .NumericDouble),
        // 401, 402 and 403
        "consignmentNumber": GS1ApplicationIdentifier("401", length: 30, type: .AlphaNumeric, dynamicLength: true),
        "shipmentIdentificationNumber": GS1ApplicationIdentifier("402", length: 17, type: .AlphaNumeric),
        "routingCode": GS1ApplicationIdentifier("403", length: 30, type: .AlphaNumeric, dynamicLength: true),
        //400 FNC1     240-> N3+X...30
        "orderNumber": GS1ApplicationIdentifier("400", length:30, type: .AlphaNumeric, dynamicLength:true),
        // 410-417 GLNs
        "shipToLocationGLN": GS1ApplicationIdentifier("410", length: 13, type: .AlphaNumeric),
        "billToGLN": GS1ApplicationIdentifier("411", length: 13, type: .AlphaNumeric),
        "purchaseFromGLN": GS1ApplicationIdentifier("412", length: 13, type: .AlphaNumeric),
        "shipForLocationGLN": GS1ApplicationIdentifier("413", length: 13, type: .AlphaNumeric),
        "physicalLocationGLN": GS1ApplicationIdentifier("414", length: 13, type: .AlphaNumeric),
        "payToGLN": GS1ApplicationIdentifier("415", length: 13, type: .AlphaNumeric),
        "productionOrServiceLocationGLN": GS1ApplicationIdentifier("416", length: 13, type: .AlphaNumeric),
        "partyGLN": GS1ApplicationIdentifier("417", length: 13, type: .AlphaNumeric),
        // 420-421
        "shipToPostalCode": GS1ApplicationIdentifier("420", length: 20, type: .AlphaNumeric, dynamicLength: true),
        "shipToPostalCodeWithCountry": GS1ApplicationIdentifier("421", length: 12, type: .AlphaNumeric, dynamicLength: true),
        "countryOfOrigin": GS1ApplicationIdentifier("422", length:3, type: .AlphaNumeric),
        // 423-427
        "countriesOfInitialProcessing": GS1ApplicationIdentifier("423", length: 15, type: .AlphaNumeric, dynamicLength: true),
        "countryOfProcessing": GS1ApplicationIdentifier("424", length: 3, type: .AlphaNumeric),
        "countriesOfDisassembly": GS1ApplicationIdentifier("425", length: 15, type: .AlphaNumeric, dynamicLength: true),
        "countryOfFullProcessing": GS1ApplicationIdentifier("426", length: 3, type: .AlphaNumeric),
        "originSubdivision": GS1ApplicationIdentifier("427", length: 3, type: .AlphaNumeric, dynamicLength: true),
        // N3+X..20 (FNC1)
        "nhrnPZN": GS1ApplicationIdentifier("710", length: 20, type: .AlphaNumeric, dynamicLength: true),
        "nhrnCIP": GS1ApplicationIdentifier("711", length: 20, type: .AlphaNumeric, dynamicLength: true),
        "nhrnCN": GS1ApplicationIdentifier("712", length: 20, type: .AlphaNumeric, dynamicLength: true),
        "nhrnDRN": GS1ApplicationIdentifier("713", length: 20, type: .AlphaNumeric, dynamicLength: true),
        "nhrnAIM": GS1ApplicationIdentifier("714", length:20, type: .AlphaNumeric, dynamicLength:true),
        "nhrnNDC": GS1ApplicationIdentifier("715", length: 20, type: .AlphaNumeric, dynamicLength: true),
        "nhrnAIC": GS1ApplicationIdentifier("716", length: 20, type: .AlphaNumeric, dynamicLength: true),
        "nhrnSRN": GS1ApplicationIdentifier("717", length: 20, type: .AlphaNumeric, dynamicLength: true),
        "expirationDateTime": GS1ApplicationIdentifier("7003", length: 10, type: .AlphaNumeric),
        // N4+X..70 (FNC1)
        "extendedPackagingURL": GS1ApplicationIdentifier("8200", length: 70, type: .AlphaNumeric, dynamicLength: true),
        // 90 N3+X..30 (FNC1)
        "informationMutuallyAgreed": GS1ApplicationIdentifier("90", length: 30, type: .AlphaNumeric, dynamicLength: true),
        // Additional AIs from the GS1 General Specifications
        "madeToOrderGTIN": GS1ApplicationIdentifier("03", length: 14, type: .AlphaNumeric),
        "maxTemperatureFahrenheit": GS1ApplicationIdentifier("4330", length: 7, type: .AlphaNumeric, dynamicLength: true),
        "maxTemperatureCelsius": GS1ApplicationIdentifier("4331", length: 7, type: .AlphaNumeric, dynamicLength: true),
        "minTemperatureFahrenheit": GS1ApplicationIdentifier("4332", length: 7, type: .AlphaNumeric, dynamicLength: true),
        "minTemperatureCelsius": GS1ApplicationIdentifier("4333", length: 7, type: .AlphaNumeric, dynamicLength: true),
        "testByDateTime": GS1ApplicationIdentifier("7011", length: 10, type: .AlphaNumeric, dynamicLength: true),
        "ufrgtUnitType": GS1ApplicationIdentifier("7041", length: 4, type: .AlphaNumeric, dynamicLength: true),
        "certificationReference1": GS1ApplicationIdentifier("7230", length: 30, type: .AlphaNumeric, dynamicLength: true),
        "certificationReference2": GS1ApplicationIdentifier("7231", length: 30, type: .AlphaNumeric, dynamicLength: true),
        "certificationReference3": GS1ApplicationIdentifier("7232", length: 30, type: .AlphaNumeric, dynamicLength: true),
        "certificationReference4": GS1ApplicationIdentifier("7233", length: 30, type: .AlphaNumeric, dynamicLength: true),
        "certificationReference5": GS1ApplicationIdentifier("7234", length: 30, type: .AlphaNumeric, dynamicLength: true),
        "certificationReference6": GS1ApplicationIdentifier("7235", length: 30, type: .AlphaNumeric, dynamicLength: true),
        "certificationReference7": GS1ApplicationIdentifier("7236", length: 30, type: .AlphaNumeric, dynamicLength: true),
        "certificationReference8": GS1ApplicationIdentifier("7237", length: 30, type: .AlphaNumeric, dynamicLength: true),
        "certificationReference9": GS1ApplicationIdentifier("7238", length: 30, type: .AlphaNumeric, dynamicLength: true),
        "certificationReference10": GS1ApplicationIdentifier("7239", length: 30, type: .AlphaNumeric, dynamicLength: true),
        "aidcMediaType": GS1ApplicationIdentifier("7241", length: 2, type: .AlphaNumeric),
        "versionControlNumber": GS1ApplicationIdentifier("7242", length: 25, type: .AlphaNumeric, dynamicLength: true),
        "dateOfBirth": GS1ApplicationIdentifier("7250", length: 8, type: .AlphaNumeric),
        "dateOfBirthWithTime": GS1ApplicationIdentifier("7251", length: 12, type: .AlphaNumeric),
        "biologicalSex": GS1ApplicationIdentifier("7252", length: 1, type: .Numeric),
        "familyName": GS1ApplicationIdentifier("7253", length: 40, type: .AlphaNumeric, dynamicLength: true),
        "givenName": GS1ApplicationIdentifier("7254", length: 40, type: .AlphaNumeric, dynamicLength: true),
        "nameSuffix": GS1ApplicationIdentifier("7255", length: 10, type: .AlphaNumeric, dynamicLength: true),
        "fullName": GS1ApplicationIdentifier("7256", length: 90, type: .AlphaNumeric, dynamicLength: true),
        "personalAddress": GS1ApplicationIdentifier("7257", length: 70, type: .AlphaNumeric, dynamicLength: true),
        "birthSequence": GS1ApplicationIdentifier("7258", length: 3, type: .AlphaNumeric),
        "babyGivenName": GS1ApplicationIdentifier("7259", length: 40, type: .AlphaNumeric, dynamicLength: true),
        "manufacturersUniqueDeviceIdentifier": GS1ApplicationIdentifier("8014", length: 25, type: .AlphaNumeric, dynamicLength: true),
        "imei": GS1ApplicationIdentifier("8040", length: 15, type: .AlphaNumeric),
        "imei2": GS1ApplicationIdentifier("8041", length: 15, type: .AlphaNumeric),
        "esimIdentifier": GS1ApplicationIdentifier("8042", length: 32, type: .AlphaNumeric),
        "psimIdentifier": GS1ApplicationIdentifier("8043", length: 20, type: .AlphaNumeric, dynamicLength: true),
        "thirdPartyControlledSerialNumber": GS1ApplicationIdentifier("235", length: 28, type: .AlphaNumeric, dynamicLength: true),
        "packagingComponentNumber": GS1ApplicationIdentifier("243", length: 20, type: .AlphaNumeric, dynamicLength: true),
        "globalDocumentTypeIdentifier": GS1ApplicationIdentifier("253", length: 30, type: .AlphaNumeric, dynamicLength: true),
        "glnExtensionComponent": GS1ApplicationIdentifier("254", length: 20, type: .AlphaNumeric, dynamicLength: true),
        "globalCouponNumber": GS1ApplicationIdentifier("255", length: 25, type: .AlphaNumeric, dynamicLength: true),
        "lengthInInches": GS1ApplicationIdentifier("321", length: 6, type: .NumericDouble),
        "lengthInFeet": GS1ApplicationIdentifier("322", length: 6, type: .NumericDouble),
        "lengthInYards": GS1ApplicationIdentifier("323", length: 6, type: .NumericDouble),
        "widthInInches": GS1ApplicationIdentifier("324", length: 6, type: .NumericDouble),
        "widthInFeet": GS1ApplicationIdentifier("325", length: 6, type: .NumericDouble),
        "widthInYards": GS1ApplicationIdentifier("326", length: 6, type: .NumericDouble),
        "heightInInches": GS1ApplicationIdentifier("327", length: 6, type: .NumericDouble),
        "heightInFeet": GS1ApplicationIdentifier("328", length: 6, type: .NumericDouble),
        "heightInYards": GS1ApplicationIdentifier("329", length: 6, type: .NumericDouble),
        "logisticLengthInMeters": GS1ApplicationIdentifier("331", length: 6, type: .NumericDouble),
        "logisticWidthInMeters": GS1ApplicationIdentifier("332", length: 6, type: .NumericDouble),
        "logisticHeightInMeters": GS1ApplicationIdentifier("333", length: 6, type: .NumericDouble),
        "logisticAreaInSquareMeters": GS1ApplicationIdentifier("334", length: 6, type: .NumericDouble),
        "logisticVolumeInLiters": GS1ApplicationIdentifier("335", length: 6, type: .NumericDouble),
        "logisticVolumeInCubicMeters": GS1ApplicationIdentifier("336", length: 6, type: .NumericDouble),
        "kilogramsPerSquareMeter": GS1ApplicationIdentifier("337", length: 6, type: .NumericDouble),
        "logisticLengthInInches": GS1ApplicationIdentifier("341", length: 6, type: .NumericDouble),
        "logisticLengthInFeet": GS1ApplicationIdentifier("342", length: 6, type: .NumericDouble),
        "logisticLengthInYards": GS1ApplicationIdentifier("343", length: 6, type: .NumericDouble),
        "logisticWidthInInches": GS1ApplicationIdentifier("344", length: 6, type: .NumericDouble),
        "logisticWidthInFeet": GS1ApplicationIdentifier("345", length: 6, type: .NumericDouble),
        "logisticWidthInYards": GS1ApplicationIdentifier("346", length: 6, type: .NumericDouble),
        "logisticHeightInInches": GS1ApplicationIdentifier("347", length: 6, type: .NumericDouble),
        "logisticHeightInFeet": GS1ApplicationIdentifier("348", length: 6, type: .NumericDouble),
        "logisticHeightInYards": GS1ApplicationIdentifier("349", length: 6, type: .NumericDouble),
        "areaInSquareInches": GS1ApplicationIdentifier("350", length: 6, type: .NumericDouble),
        "areaInSquareFeet": GS1ApplicationIdentifier("351", length: 6, type: .NumericDouble),
        "areaInSquareYards": GS1ApplicationIdentifier("352", length: 6, type: .NumericDouble),
        "logisticAreaInSquareInches": GS1ApplicationIdentifier("353", length: 6, type: .NumericDouble),
        "logisticAreaInSquareFeet": GS1ApplicationIdentifier("354", length: 6, type: .NumericDouble),
        "logisticAreaInSquareYards": GS1ApplicationIdentifier("355", length: 6, type: .NumericDouble),
        "netWeightInTroyOunces": GS1ApplicationIdentifier("356", length: 6, type: .NumericDouble),
        "netWeightInOunces": GS1ApplicationIdentifier("357", length: 6, type: .NumericDouble),
        "netVolumeInQuarts": GS1ApplicationIdentifier("360", length: 6, type: .NumericDouble),
        "netVolumeInGallons": GS1ApplicationIdentifier("361", length: 6, type: .NumericDouble),
        "logisticVolumeInQuarts": GS1ApplicationIdentifier("362", length: 6, type: .NumericDouble),
        "logisticVolumeInGallons": GS1ApplicationIdentifier("363", length: 6, type: .NumericDouble),
        "netVolumeInCubicInches": GS1ApplicationIdentifier("364", length: 6, type: .NumericDouble),
        "netVolumeInCubicFeet": GS1ApplicationIdentifier("365", length: 6, type: .NumericDouble),
        "netVolumeInCubicYards": GS1ApplicationIdentifier("366", length: 6, type: .NumericDouble),
        "logisticVolumeInCubicInches": GS1ApplicationIdentifier("367", length: 6, type: .NumericDouble),
        "logisticVolumeInCubicFeet": GS1ApplicationIdentifier("368", length: 6, type: .NumericDouble),
        "logisticVolumeInCubicYards": GS1ApplicationIdentifier("369", length: 6, type: .NumericDouble),
        "shipToCompanyName": GS1ApplicationIdentifier("4300", length: 35, type: .AlphaNumeric, dynamicLength: true),
        "shipToContactName": GS1ApplicationIdentifier("4301", length: 35, type: .AlphaNumeric, dynamicLength: true),
        "shipToAddressLine1": GS1ApplicationIdentifier("4302", length: 70, type: .AlphaNumeric, dynamicLength: true),
        "shipToAddressLine2": GS1ApplicationIdentifier("4303", length: 70, type: .AlphaNumeric, dynamicLength: true),
        "shipToSuburb": GS1ApplicationIdentifier("4304", length: 70, type: .AlphaNumeric, dynamicLength: true),
        "shipToLocality": GS1ApplicationIdentifier("4305", length: 70, type: .AlphaNumeric, dynamicLength: true),
        "shipToRegion": GS1ApplicationIdentifier("4306", length: 70, type: .AlphaNumeric, dynamicLength: true),
        "shipToCountryCode": GS1ApplicationIdentifier("4307", length: 2, type: .AlphaNumeric),
        "shipToTelephoneNumber": GS1ApplicationIdentifier("4308", length: 30, type: .AlphaNumeric, dynamicLength: true),
        "shipToGeoLocation": GS1ApplicationIdentifier("4309", length: 20, type: .AlphaNumeric),
        "returnToCompanyName": GS1ApplicationIdentifier("4310", length: 35, type: .AlphaNumeric, dynamicLength: true),
        "returnToContactName": GS1ApplicationIdentifier("4311", length: 35, type: .AlphaNumeric, dynamicLength: true),
        "returnToAddressLine1": GS1ApplicationIdentifier("4312", length: 70, type: .AlphaNumeric, dynamicLength: true),
        "returnToAddressLine2": GS1ApplicationIdentifier("4313", length: 70, type: .AlphaNumeric, dynamicLength: true),
        "returnToSuburb": GS1ApplicationIdentifier("4314", length: 70, type: .AlphaNumeric, dynamicLength: true),
        "returnToLocality": GS1ApplicationIdentifier("4315", length: 70, type: .AlphaNumeric, dynamicLength: true),
        "returnToRegion": GS1ApplicationIdentifier("4316", length: 70, type: .AlphaNumeric, dynamicLength: true),
        "returnToCountryCode": GS1ApplicationIdentifier("4317", length: 2, type: .AlphaNumeric),
        "returnToPostalCode": GS1ApplicationIdentifier("4318", length: 20, type: .AlphaNumeric, dynamicLength: true),
        "returnToTelephoneNumber": GS1ApplicationIdentifier("4319", length: 30, type: .AlphaNumeric, dynamicLength: true),
        "serviceCodeDescription": GS1ApplicationIdentifier("4320", length: 35, type: .AlphaNumeric, dynamicLength: true),
        "dangerousGoodsFlag": GS1ApplicationIdentifier("4321", length: 1, type: .Numeric),
        "authorityToLeaveFlag": GS1ApplicationIdentifier("4322", length: 1, type: .Numeric),
        "signatureRequiredFlag": GS1ApplicationIdentifier("4323", length: 1, type: .Numeric),
        "notBeforeDeliveryDateTime": GS1ApplicationIdentifier("4324", length: 10, type: .AlphaNumeric),
        "notAfterDeliveryDateTime": GS1ApplicationIdentifier("4325", length: 10, type: .AlphaNumeric),
        "releaseDate": GS1ApplicationIdentifier(dateIdentifier: "4326"),
        "nsnNatoStockNumber": GS1ApplicationIdentifier("7001", length: 13, type: .AlphaNumeric),
        "meatCarcassCuts": GS1ApplicationIdentifier("7002", length: 30, type: .AlphaNumeric, dynamicLength: true),
        "activePotency": GS1ApplicationIdentifier("7004", length: 4, type: .Numeric, dynamicLength: true),
        "catchArea": GS1ApplicationIdentifier("7005", length: 12, type: .AlphaNumeric, dynamicLength: true),
        "firstFreezeDate": GS1ApplicationIdentifier(dateIdentifier: "7006"),
        "harvestDate": GS1ApplicationIdentifier("7007", length: 12, type: .AlphaNumeric, dynamicLength: true),
        "speciesForFisheryPurposes": GS1ApplicationIdentifier("7008", length: 3, type: .AlphaNumeric, dynamicLength: true),
        "fishingGearType": GS1ApplicationIdentifier("7009", length: 10, type: .AlphaNumeric, dynamicLength: true),
        "productionMethod": GS1ApplicationIdentifier("7010", length: 2, type: .AlphaNumeric, dynamicLength: true),
        "refurbishmentLotID": GS1ApplicationIdentifier("7020", length: 20, type: .AlphaNumeric, dynamicLength: true),
        "functionalStatus": GS1ApplicationIdentifier("7021", length: 20, type: .AlphaNumeric, dynamicLength: true),
        "revisionStatus": GS1ApplicationIdentifier("7022", length: 20, type: .AlphaNumeric, dynamicLength: true),
        "giaiOfAssembly": GS1ApplicationIdentifier("7023", length: 30, type: .AlphaNumeric, dynamicLength: true),
        "processorApproval0": GS1ApplicationIdentifier("7030", length: 30, type: .AlphaNumeric, dynamicLength: true),
        "processorApproval1": GS1ApplicationIdentifier("7031", length: 30, type: .AlphaNumeric, dynamicLength: true),
        "processorApproval2": GS1ApplicationIdentifier("7032", length: 30, type: .AlphaNumeric, dynamicLength: true),
        "processorApproval3": GS1ApplicationIdentifier("7033", length: 30, type: .AlphaNumeric, dynamicLength: true),
        "processorApproval4": GS1ApplicationIdentifier("7034", length: 30, type: .AlphaNumeric, dynamicLength: true),
        "processorApproval5": GS1ApplicationIdentifier("7035", length: 30, type: .AlphaNumeric, dynamicLength: true),
        "processorApproval6": GS1ApplicationIdentifier("7036", length: 30, type: .AlphaNumeric, dynamicLength: true),
        "processorApproval7": GS1ApplicationIdentifier("7037", length: 30, type: .AlphaNumeric, dynamicLength: true),
        "processorApproval8": GS1ApplicationIdentifier("7038", length: 30, type: .AlphaNumeric, dynamicLength: true),
        "processorApproval9": GS1ApplicationIdentifier("7039", length: 30, type: .AlphaNumeric, dynamicLength: true),
        "uicWithExtension": GS1ApplicationIdentifier("7040", length: 4, type: .AlphaNumeric),
        "protocolIdentifier": GS1ApplicationIdentifier("7240", length: 20, type: .AlphaNumeric, dynamicLength: true),
        "rollProducts": GS1ApplicationIdentifier("8001", length: 14, type: .AlphaNumeric),
        "cellularMobileTelephoneIdentifier": GS1ApplicationIdentifier("8002", length: 20, type: .AlphaNumeric, dynamicLength: true),
        "globalReturnableAssetIdentifier": GS1ApplicationIdentifier("8003", length: 30, type: .AlphaNumeric, dynamicLength: true),
        "globalIndividualAssetIdentifier": GS1ApplicationIdentifier("8004", length: 30, type: .AlphaNumeric, dynamicLength: true),
        "pricePerUnitOfMeasure": GS1ApplicationIdentifier("8005", length: 6, type: .Numeric),
        "itip": GS1ApplicationIdentifier("8006", length: 18, type: .AlphaNumeric),
        "iban": GS1ApplicationIdentifier("8007", length: 34, type: .AlphaNumeric, dynamicLength: true),
        "productionDateAndTime": GS1ApplicationIdentifier("8008", length: 12, type: .AlphaNumeric, dynamicLength: true),
        "opticallyReadableSensorIndicator": GS1ApplicationIdentifier("8009", length: 50, type: .AlphaNumeric, dynamicLength: true),
        "componentPartIdentifier": GS1ApplicationIdentifier("8010", length: 30, type: .AlphaNumeric, dynamicLength: true),
        "componentPartIdentifierSerialNumber": GS1ApplicationIdentifier("8011", length: 12, type: .Numeric, dynamicLength: true),
        "softwareVersion": GS1ApplicationIdentifier("8012", length: 20, type: .AlphaNumeric, dynamicLength: true),
        "globalModelNumber": GS1ApplicationIdentifier("8013", length: 25, type: .AlphaNumeric, dynamicLength: true),
        "gsrnProvider": GS1ApplicationIdentifier("8017", length: 18, type: .AlphaNumeric),
        "gsrnRecipient": GS1ApplicationIdentifier("8018", length: 18, type: .AlphaNumeric),
        "serviceRelationInstanceNumber": GS1ApplicationIdentifier("8019", length: 10, type: .Numeric, dynamicLength: true),
        "paymentSlipReferenceNumber": GS1ApplicationIdentifier("8020", length: 25, type: .AlphaNumeric, dynamicLength: true),
        "itipOfContainedTradeItems": GS1ApplicationIdentifier("8026", length: 18, type: .AlphaNumeric),
        "digitalSignature": GS1ApplicationIdentifier("8030", length: 90, type: .AlphaNumeric, dynamicLength: true),
        "couponCodeNorthAmerica": GS1ApplicationIdentifier("8110", length: 70, type: .AlphaNumeric, dynamicLength: true),
        "loyaltyPoints": GS1ApplicationIdentifier("8111", length: 4, type: .Numeric),
        "paperlessCouponCodeNorthAmerica": GS1ApplicationIdentifier("8112", length: 70, type: .AlphaNumeric, dynamicLength: true),
        "companyInternalInformation1": GS1ApplicationIdentifier("91", length: 90, type: .AlphaNumeric, dynamicLength: true),
        "companyInternalInformation2": GS1ApplicationIdentifier("92", length: 90, type: .AlphaNumeric, dynamicLength: true),
        "companyInternalInformation3": GS1ApplicationIdentifier("93", length: 90, type: .AlphaNumeric, dynamicLength: true),
        "companyInternalInformation4": GS1ApplicationIdentifier("94", length: 90, type: .AlphaNumeric, dynamicLength: true),
        "companyInternalInformation5": GS1ApplicationIdentifier("95", length: 90, type: .AlphaNumeric, dynamicLength: true),
        "companyInternalInformation6": GS1ApplicationIdentifier("96", length: 90, type: .AlphaNumeric, dynamicLength: true),
        "companyInternalInformation7": GS1ApplicationIdentifier("97", length: 90, type: .AlphaNumeric, dynamicLength: true),
        "companyInternalInformation8": GS1ApplicationIdentifier("98", length: 90, type: .AlphaNumeric, dynamicLength: true),
        "companyInternalInformation9": GS1ApplicationIdentifier("99", length: 90, type: .AlphaNumeric, dynamicLength: true),
    ]
    /** Keys of the built-in application identifiers. Custom application identifiers with the same identifier take precedence over them. */
    private lazy var builtInKeys: Set<String> = Set(applicationIdentifiers.keys)
    
    /** Application identifiers used for parsing. Built-in identifiers are left out if a custom one uses the same identifier */
    private var activeApplicationIdentifiers: [GS1ApplicationIdentifier] {
        let customIdentifiers = Set(applicationIdentifiers.filter{ !builtInKeys.contains($0.key) }.map{ $0.value.identifier })
        return applicationIdentifiers
            .filter{ !(builtInKeys.contains($0.key) && customIdentifiers.contains($0.value.identifier)) }
            .map{ $0.value }
    }
    
    /** Dictionary containing all application identifiers that have a value  */
    var filledApplicationIdentifiers: [String: GS1ApplicationIdentifier]{
        get{
            return self.applicationIdentifiers.filter{ $0.value.rawValue != nil }
        }
    }
    
    /** Mapping for User Friendly Usage */
    public var serialShippingContainerCode: String? {get{return applicationIdentifiers["serialShippingContainerCode"]!.stringValue}}
    public var gtin: String?{ get {return applicationIdentifiers["gtin"]!.stringValue} }
    public var gtinOfContainedTradeItems: String? {get{return applicationIdentifiers["gtinOfContainedTradeItems"]!.stringValue}}
    public var lotNumber: String?{ get {return applicationIdentifiers["lotNumber"]!.stringValue} }
    public var productionDate: Date? {get{return applicationIdentifiers["productionDate"]!.dateValue}}
    public var dueDate: Date? {get{return applicationIdentifiers["dueDate"]!.dateValue}}
    public var packagingDate: Date? {get{return applicationIdentifiers["packagingDate"]!.dateValue}}
    public var bestBeforeDate: Date? {get{return applicationIdentifiers["bestBeforeDate"]!.dateValue}}
    public var sellByDate: Date? {get{return applicationIdentifiers["sellByDate"]!.dateValue}}
    public var expirationDate: Date?{ get {return applicationIdentifiers["expirationDate"]!.dateValue} }
    public var productVariant: String? {get{return applicationIdentifiers["productVariant"]!.stringValue}}
    public var serialNumber: String?{ get {return applicationIdentifiers["serialNumber"]!.stringValue} }
    public var consumerProductVariant: String? {get{return applicationIdentifiers["consumerProductVariant"]!.stringValue}}
    @available(*, deprecated, renamed: "consumerProductVariant")
    public var secondaryDataFields: String? {get{return consumerProductVariant}}
    public var countOfItems: Int?{ get {return applicationIdentifiers["countOfItems"]!.intValue} }
    public var numberOfUnitsContained: String? {get{return applicationIdentifiers["numberOfUnitsContained"]!.stringValue}}
    public var productWeightInKg: Double? {get{return applicationIdentifiers["productWeightInKg"]!.doubleValue}}
    public var grossWeightInKg: Double? {get{return applicationIdentifiers["grossWeightInKg"]!.doubleValue}}
    public var lengthInMeters: Double? {get{return applicationIdentifiers["lengthInMeters"]!.doubleValue}}
    public var widthInMeters: Double? {get{return applicationIdentifiers["widthInMeters"]!.doubleValue}}
    public var heightInMeters: Double? {get{return applicationIdentifiers["heightInMeters"]!.doubleValue}}
    public var areaInSquareMeters: Double? {get{return applicationIdentifiers["areaInSquareMeters"]!.doubleValue}}
    public var netVolumeInLiters: Double? {get{return applicationIdentifiers["netVolumeInLiters"]!.doubleValue}}
    public var netVolumeInCubicMeters: Double? {get{return applicationIdentifiers["netVolumeInCubicMeters"]!.doubleValue}}
    public var netWeightInPounds: Double? {get{return applicationIdentifiers["netWeightInPounds"]!.doubleValue}}
    public var grossWeightInPounds: Double? {get{return applicationIdentifiers["grossWeightInPounds"]!.doubleValue}}
    
    public var additionalProductIdentification: String? {get{return applicationIdentifiers["additionalProductIdentification"]!.stringValue}}
    public var customerPartNumber: String? {get{return applicationIdentifiers["customerPartNumber"]!.stringValue}}
    public var madeToOrderVariationNumber: String? {get{return applicationIdentifiers["madeToOrderVariationNumber"]!.stringValue}}
    public var secondarySerialNumber: String? {get{return applicationIdentifiers["secondarySerialNumber"]!.stringValue}}
    public var referenceToSourceEntity: String? {get{return applicationIdentifiers["referenceToSourceEntity"]!.stringValue}}
    public var priceSingleMonetaryArea: Double? {get{return applicationIdentifiers["priceSingleMonetaryArea"]!.doubleValue}}
    public var priceAndISO: Double? {get{return applicationIdentifiers["priceAndISO"]!.doubleValue}}
    public var pricePerUOM: Double? {get{return applicationIdentifiers["pricePerUOM"]!.doubleValue}}
    public var amountPayable: Double? {get{return applicationIdentifiers["amountPayable"]!.doubleValue}}
    public var amountPayableWithISO: Double? {get{return applicationIdentifiers["amountPayableWithISO"]!.doubleValue}}
    public var amountPayableWithISOCurrencyCode: String? {get{return applicationIdentifiers["amountPayableWithISO"]!.isoCurrencyCode}}
    public var priceAndISOCurrencyCode: String? {get{return applicationIdentifiers["priceAndISO"]!.isoCurrencyCode}}
    public var percentageDiscount: Double? {get{return applicationIdentifiers["percentageDiscount"]!.doubleValue}}
    public var consignmentNumber: String? {get{return applicationIdentifiers["consignmentNumber"]!.stringValue}}
    public var shipmentIdentificationNumber: String? {get{return applicationIdentifiers["shipmentIdentificationNumber"]!.stringValue}}
    public var routingCode: String? {get{return applicationIdentifiers["routingCode"]!.stringValue}}
    public var shipToLocationGLN: String? {get{return applicationIdentifiers["shipToLocationGLN"]!.stringValue}}
    public var billToGLN: String? {get{return applicationIdentifiers["billToGLN"]!.stringValue}}
    public var purchaseFromGLN: String? {get{return applicationIdentifiers["purchaseFromGLN"]!.stringValue}}
    public var shipForLocationGLN: String? {get{return applicationIdentifiers["shipForLocationGLN"]!.stringValue}}
    public var physicalLocationGLN: String? {get{return applicationIdentifiers["physicalLocationGLN"]!.stringValue}}
    public var payToGLN: String? {get{return applicationIdentifiers["payToGLN"]!.stringValue}}
    public var productionOrServiceLocationGLN: String? {get{return applicationIdentifiers["productionOrServiceLocationGLN"]!.stringValue}}
    public var partyGLN: String? {get{return applicationIdentifiers["partyGLN"]!.stringValue}}
    public var shipToPostalCode: String? {get{return applicationIdentifiers["shipToPostalCode"]!.stringValue}}
    public var shipToPostalCodeWithCountry: String? {get{return applicationIdentifiers["shipToPostalCodeWithCountry"]!.stringValue}}
    public var countryOfOrigin: String? {get{return applicationIdentifiers["countryOfOrigin"]!.stringValue}}
    public var countriesOfInitialProcessing: String? {get{return applicationIdentifiers["countriesOfInitialProcessing"]!.stringValue}}
    public var countryOfProcessing: String? {get{return applicationIdentifiers["countryOfProcessing"]!.stringValue}}
    public var countriesOfDisassembly: String? {get{return applicationIdentifiers["countriesOfDisassembly"]!.stringValue}}
    public var countryOfFullProcessing: String? {get{return applicationIdentifiers["countryOfFullProcessing"]!.stringValue}}
    public var originSubdivision: String? {get{return applicationIdentifiers["originSubdivision"]!.stringValue}}
    public var nationalHealthcareReimbursementNumberAIM: String? {get{return applicationIdentifiers["nhrnAIM"]!.stringValue}}
    public var nationalHealthcareReimbursementNumberPZN: String? {get{return applicationIdentifiers["nhrnPZN"]!.stringValue}}
    public var nationalHealthcareReimbursementNumberCIP: String? {get{return applicationIdentifiers["nhrnCIP"]!.stringValue}}
    public var nationalHealthcareReimbursementNumberCN: String? {get{return applicationIdentifiers["nhrnCN"]!.stringValue}}
    public var nationalHealthcareReimbursementNumberDRN: String? {get{return applicationIdentifiers["nhrnDRN"]!.stringValue}}
    public var nationalHealthcareReimbursementNumberNDC: String? {get{return applicationIdentifiers["nhrnNDC"]!.stringValue}}
    public var nationalHealthcareReimbursementNumberAIC: String? {get{return applicationIdentifiers["nhrnAIC"]!.stringValue}}
    public var nationalHealthcareReimbursementNumberSRN: String? {get{return applicationIdentifiers["nhrnSRN"]!.stringValue}}
    public var expirationDateTime: String? {get{return applicationIdentifiers["expirationDateTime"]!.stringValue}}
    public var extendedPackagingURL: String?{ get {return applicationIdentifiers["extendedPackagingURL"]!.stringValue} }
    public var madeToOrderGTIN: String? {get{return applicationIdentifiers["madeToOrderGTIN"]!.stringValue}}
    public var maxTemperatureFahrenheit: String? {get{return applicationIdentifiers["maxTemperatureFahrenheit"]!.stringValue}}
    public var maxTemperatureCelsius: String? {get{return applicationIdentifiers["maxTemperatureCelsius"]!.stringValue}}
    public var minTemperatureFahrenheit: String? {get{return applicationIdentifiers["minTemperatureFahrenheit"]!.stringValue}}
    public var minTemperatureCelsius: String? {get{return applicationIdentifiers["minTemperatureCelsius"]!.stringValue}}
    public var testByDateTime: String? {get{return applicationIdentifiers["testByDateTime"]!.stringValue}}
    public var ufrgtUnitType: String? {get{return applicationIdentifiers["ufrgtUnitType"]!.stringValue}}
    public var certificationReference1: String? {get{return applicationIdentifiers["certificationReference1"]!.stringValue}}
    public var certificationReference2: String? {get{return applicationIdentifiers["certificationReference2"]!.stringValue}}
    public var certificationReference3: String? {get{return applicationIdentifiers["certificationReference3"]!.stringValue}}
    public var certificationReference4: String? {get{return applicationIdentifiers["certificationReference4"]!.stringValue}}
    public var certificationReference5: String? {get{return applicationIdentifiers["certificationReference5"]!.stringValue}}
    public var certificationReference6: String? {get{return applicationIdentifiers["certificationReference6"]!.stringValue}}
    public var certificationReference7: String? {get{return applicationIdentifiers["certificationReference7"]!.stringValue}}
    public var certificationReference8: String? {get{return applicationIdentifiers["certificationReference8"]!.stringValue}}
    public var certificationReference9: String? {get{return applicationIdentifiers["certificationReference9"]!.stringValue}}
    public var certificationReference10: String? {get{return applicationIdentifiers["certificationReference10"]!.stringValue}}
    public var aidcMediaType: String? {get{return applicationIdentifiers["aidcMediaType"]!.stringValue}}
    public var versionControlNumber: String? {get{return applicationIdentifiers["versionControlNumber"]!.stringValue}}
    public var dateOfBirth: String? {get{return applicationIdentifiers["dateOfBirth"]!.stringValue}}
    public var dateOfBirthWithTime: String? {get{return applicationIdentifiers["dateOfBirthWithTime"]!.stringValue}}
    public var biologicalSex: Int? {get{return applicationIdentifiers["biologicalSex"]!.intValue}}
    public var familyName: String? {get{return applicationIdentifiers["familyName"]!.stringValue}}
    public var givenName: String? {get{return applicationIdentifiers["givenName"]!.stringValue}}
    public var nameSuffix: String? {get{return applicationIdentifiers["nameSuffix"]!.stringValue}}
    public var fullName: String? {get{return applicationIdentifiers["fullName"]!.stringValue}}
    public var personalAddress: String? {get{return applicationIdentifiers["personalAddress"]!.stringValue}}
    public var birthSequence: String? {get{return applicationIdentifiers["birthSequence"]!.stringValue}}
    public var babyGivenName: String? {get{return applicationIdentifiers["babyGivenName"]!.stringValue}}
    public var manufacturersUniqueDeviceIdentifier: String? {get{return applicationIdentifiers["manufacturersUniqueDeviceIdentifier"]!.stringValue}}
    public var imei: String? {get{return applicationIdentifiers["imei"]!.stringValue}}
    public var imei2: String? {get{return applicationIdentifiers["imei2"]!.stringValue}}
    public var esimIdentifier: String? {get{return applicationIdentifiers["esimIdentifier"]!.stringValue}}
    public var psimIdentifier: String? {get{return applicationIdentifiers["psimIdentifier"]!.stringValue}}
    public var orderNumber: String? {get{return applicationIdentifiers["orderNumber"]!.stringValue}}
    public var informationMutuallyAgreed: String? {get{return applicationIdentifiers["informationMutuallyAgreed"]!.stringValue}}
    public var thirdPartyControlledSerialNumber: String? {get{return applicationIdentifiers["thirdPartyControlledSerialNumber"]!.stringValue}}
    public var packagingComponentNumber: String? {get{return applicationIdentifiers["packagingComponentNumber"]!.stringValue}}
    public var globalDocumentTypeIdentifier: String? {get{return applicationIdentifiers["globalDocumentTypeIdentifier"]!.stringValue}}
    public var glnExtensionComponent: String? {get{return applicationIdentifiers["glnExtensionComponent"]!.stringValue}}
    public var globalCouponNumber: String? {get{return applicationIdentifiers["globalCouponNumber"]!.stringValue}}
    public var lengthInInches: Double? {get{return applicationIdentifiers["lengthInInches"]!.doubleValue}}
    public var lengthInFeet: Double? {get{return applicationIdentifiers["lengthInFeet"]!.doubleValue}}
    public var lengthInYards: Double? {get{return applicationIdentifiers["lengthInYards"]!.doubleValue}}
    public var widthInInches: Double? {get{return applicationIdentifiers["widthInInches"]!.doubleValue}}
    public var widthInFeet: Double? {get{return applicationIdentifiers["widthInFeet"]!.doubleValue}}
    public var widthInYards: Double? {get{return applicationIdentifiers["widthInYards"]!.doubleValue}}
    public var heightInInches: Double? {get{return applicationIdentifiers["heightInInches"]!.doubleValue}}
    public var heightInFeet: Double? {get{return applicationIdentifiers["heightInFeet"]!.doubleValue}}
    public var heightInYards: Double? {get{return applicationIdentifiers["heightInYards"]!.doubleValue}}
    public var logisticLengthInMeters: Double? {get{return applicationIdentifiers["logisticLengthInMeters"]!.doubleValue}}
    public var logisticWidthInMeters: Double? {get{return applicationIdentifiers["logisticWidthInMeters"]!.doubleValue}}
    public var logisticHeightInMeters: Double? {get{return applicationIdentifiers["logisticHeightInMeters"]!.doubleValue}}
    public var logisticAreaInSquareMeters: Double? {get{return applicationIdentifiers["logisticAreaInSquareMeters"]!.doubleValue}}
    public var logisticVolumeInLiters: Double? {get{return applicationIdentifiers["logisticVolumeInLiters"]!.doubleValue}}
    public var logisticVolumeInCubicMeters: Double? {get{return applicationIdentifiers["logisticVolumeInCubicMeters"]!.doubleValue}}
    public var kilogramsPerSquareMeter: Double? {get{return applicationIdentifiers["kilogramsPerSquareMeter"]!.doubleValue}}
    public var logisticLengthInInches: Double? {get{return applicationIdentifiers["logisticLengthInInches"]!.doubleValue}}
    public var logisticLengthInFeet: Double? {get{return applicationIdentifiers["logisticLengthInFeet"]!.doubleValue}}
    public var logisticLengthInYards: Double? {get{return applicationIdentifiers["logisticLengthInYards"]!.doubleValue}}
    public var logisticWidthInInches: Double? {get{return applicationIdentifiers["logisticWidthInInches"]!.doubleValue}}
    public var logisticWidthInFeet: Double? {get{return applicationIdentifiers["logisticWidthInFeet"]!.doubleValue}}
    public var logisticWidthInYards: Double? {get{return applicationIdentifiers["logisticWidthInYards"]!.doubleValue}}
    public var logisticHeightInInches: Double? {get{return applicationIdentifiers["logisticHeightInInches"]!.doubleValue}}
    public var logisticHeightInFeet: Double? {get{return applicationIdentifiers["logisticHeightInFeet"]!.doubleValue}}
    public var logisticHeightInYards: Double? {get{return applicationIdentifiers["logisticHeightInYards"]!.doubleValue}}
    public var areaInSquareInches: Double? {get{return applicationIdentifiers["areaInSquareInches"]!.doubleValue}}
    public var areaInSquareFeet: Double? {get{return applicationIdentifiers["areaInSquareFeet"]!.doubleValue}}
    public var areaInSquareYards: Double? {get{return applicationIdentifiers["areaInSquareYards"]!.doubleValue}}
    public var logisticAreaInSquareInches: Double? {get{return applicationIdentifiers["logisticAreaInSquareInches"]!.doubleValue}}
    public var logisticAreaInSquareFeet: Double? {get{return applicationIdentifiers["logisticAreaInSquareFeet"]!.doubleValue}}
    public var logisticAreaInSquareYards: Double? {get{return applicationIdentifiers["logisticAreaInSquareYards"]!.doubleValue}}
    public var netWeightInTroyOunces: Double? {get{return applicationIdentifiers["netWeightInTroyOunces"]!.doubleValue}}
    public var netWeightInOunces: Double? {get{return applicationIdentifiers["netWeightInOunces"]!.doubleValue}}
    public var netVolumeInQuarts: Double? {get{return applicationIdentifiers["netVolumeInQuarts"]!.doubleValue}}
    public var netVolumeInGallons: Double? {get{return applicationIdentifiers["netVolumeInGallons"]!.doubleValue}}
    public var logisticVolumeInQuarts: Double? {get{return applicationIdentifiers["logisticVolumeInQuarts"]!.doubleValue}}
    public var logisticVolumeInGallons: Double? {get{return applicationIdentifiers["logisticVolumeInGallons"]!.doubleValue}}
    public var netVolumeInCubicInches: Double? {get{return applicationIdentifiers["netVolumeInCubicInches"]!.doubleValue}}
    public var netVolumeInCubicFeet: Double? {get{return applicationIdentifiers["netVolumeInCubicFeet"]!.doubleValue}}
    public var netVolumeInCubicYards: Double? {get{return applicationIdentifiers["netVolumeInCubicYards"]!.doubleValue}}
    public var logisticVolumeInCubicInches: Double? {get{return applicationIdentifiers["logisticVolumeInCubicInches"]!.doubleValue}}
    public var logisticVolumeInCubicFeet: Double? {get{return applicationIdentifiers["logisticVolumeInCubicFeet"]!.doubleValue}}
    public var logisticVolumeInCubicYards: Double? {get{return applicationIdentifiers["logisticVolumeInCubicYards"]!.doubleValue}}
    public var shipToCompanyName: String? {get{return applicationIdentifiers["shipToCompanyName"]!.stringValue}}
    public var shipToContactName: String? {get{return applicationIdentifiers["shipToContactName"]!.stringValue}}
    public var shipToAddressLine1: String? {get{return applicationIdentifiers["shipToAddressLine1"]!.stringValue}}
    public var shipToAddressLine2: String? {get{return applicationIdentifiers["shipToAddressLine2"]!.stringValue}}
    public var shipToSuburb: String? {get{return applicationIdentifiers["shipToSuburb"]!.stringValue}}
    public var shipToLocality: String? {get{return applicationIdentifiers["shipToLocality"]!.stringValue}}
    public var shipToRegion: String? {get{return applicationIdentifiers["shipToRegion"]!.stringValue}}
    public var shipToCountryCode: String? {get{return applicationIdentifiers["shipToCountryCode"]!.stringValue}}
    public var shipToTelephoneNumber: String? {get{return applicationIdentifiers["shipToTelephoneNumber"]!.stringValue}}
    public var shipToGeoLocation: String? {get{return applicationIdentifiers["shipToGeoLocation"]!.stringValue}}
    public var returnToCompanyName: String? {get{return applicationIdentifiers["returnToCompanyName"]!.stringValue}}
    public var returnToContactName: String? {get{return applicationIdentifiers["returnToContactName"]!.stringValue}}
    public var returnToAddressLine1: String? {get{return applicationIdentifiers["returnToAddressLine1"]!.stringValue}}
    public var returnToAddressLine2: String? {get{return applicationIdentifiers["returnToAddressLine2"]!.stringValue}}
    public var returnToSuburb: String? {get{return applicationIdentifiers["returnToSuburb"]!.stringValue}}
    public var returnToLocality: String? {get{return applicationIdentifiers["returnToLocality"]!.stringValue}}
    public var returnToRegion: String? {get{return applicationIdentifiers["returnToRegion"]!.stringValue}}
    public var returnToCountryCode: String? {get{return applicationIdentifiers["returnToCountryCode"]!.stringValue}}
    public var returnToPostalCode: String? {get{return applicationIdentifiers["returnToPostalCode"]!.stringValue}}
    public var returnToTelephoneNumber: String? {get{return applicationIdentifiers["returnToTelephoneNumber"]!.stringValue}}
    public var serviceCodeDescription: String? {get{return applicationIdentifiers["serviceCodeDescription"]!.stringValue}}
    public var dangerousGoodsFlag: Int? {get{return applicationIdentifiers["dangerousGoodsFlag"]!.intValue}}
    public var authorityToLeaveFlag: Int? {get{return applicationIdentifiers["authorityToLeaveFlag"]!.intValue}}
    public var signatureRequiredFlag: Int? {get{return applicationIdentifiers["signatureRequiredFlag"]!.intValue}}
    public var notBeforeDeliveryDateTime: String? {get{return applicationIdentifiers["notBeforeDeliveryDateTime"]!.stringValue}}
    public var notAfterDeliveryDateTime: String? {get{return applicationIdentifiers["notAfterDeliveryDateTime"]!.stringValue}}
    public var releaseDate: Date? {get{return applicationIdentifiers["releaseDate"]!.dateValue}}
    public var nsnNatoStockNumber: String? {get{return applicationIdentifiers["nsnNatoStockNumber"]!.stringValue}}
    public var meatCarcassCuts: String? {get{return applicationIdentifiers["meatCarcassCuts"]!.stringValue}}
    public var activePotency: Int? {get{return applicationIdentifiers["activePotency"]!.intValue}}
    public var catchArea: String? {get{return applicationIdentifiers["catchArea"]!.stringValue}}
    public var firstFreezeDate: Date? {get{return applicationIdentifiers["firstFreezeDate"]!.dateValue}}
    public var harvestDate: String? {get{return applicationIdentifiers["harvestDate"]!.stringValue}}
    public var speciesForFisheryPurposes: String? {get{return applicationIdentifiers["speciesForFisheryPurposes"]!.stringValue}}
    public var fishingGearType: String? {get{return applicationIdentifiers["fishingGearType"]!.stringValue}}
    public var productionMethod: String? {get{return applicationIdentifiers["productionMethod"]!.stringValue}}
    public var refurbishmentLotID: String? {get{return applicationIdentifiers["refurbishmentLotID"]!.stringValue}}
    public var functionalStatus: String? {get{return applicationIdentifiers["functionalStatus"]!.stringValue}}
    public var revisionStatus: String? {get{return applicationIdentifiers["revisionStatus"]!.stringValue}}
    public var giaiOfAssembly: String? {get{return applicationIdentifiers["giaiOfAssembly"]!.stringValue}}
    public var processorApproval0: String? {get{return applicationIdentifiers["processorApproval0"]!.stringValue}}
    public var processorApproval1: String? {get{return applicationIdentifiers["processorApproval1"]!.stringValue}}
    public var processorApproval2: String? {get{return applicationIdentifiers["processorApproval2"]!.stringValue}}
    public var processorApproval3: String? {get{return applicationIdentifiers["processorApproval3"]!.stringValue}}
    public var processorApproval4: String? {get{return applicationIdentifiers["processorApproval4"]!.stringValue}}
    public var processorApproval5: String? {get{return applicationIdentifiers["processorApproval5"]!.stringValue}}
    public var processorApproval6: String? {get{return applicationIdentifiers["processorApproval6"]!.stringValue}}
    public var processorApproval7: String? {get{return applicationIdentifiers["processorApproval7"]!.stringValue}}
    public var processorApproval8: String? {get{return applicationIdentifiers["processorApproval8"]!.stringValue}}
    public var processorApproval9: String? {get{return applicationIdentifiers["processorApproval9"]!.stringValue}}
    public var uicWithExtension: String? {get{return applicationIdentifiers["uicWithExtension"]!.stringValue}}
    public var protocolIdentifier: String? {get{return applicationIdentifiers["protocolIdentifier"]!.stringValue}}
    public var rollProducts: String? {get{return applicationIdentifiers["rollProducts"]!.stringValue}}
    public var cellularMobileTelephoneIdentifier: String? {get{return applicationIdentifiers["cellularMobileTelephoneIdentifier"]!.stringValue}}
    public var globalReturnableAssetIdentifier: String? {get{return applicationIdentifiers["globalReturnableAssetIdentifier"]!.stringValue}}
    public var globalIndividualAssetIdentifier: String? {get{return applicationIdentifiers["globalIndividualAssetIdentifier"]!.stringValue}}
    public var pricePerUnitOfMeasure: Int? {get{return applicationIdentifiers["pricePerUnitOfMeasure"]!.intValue}}
    public var itip: String? {get{return applicationIdentifiers["itip"]!.stringValue}}
    public var iban: String? {get{return applicationIdentifiers["iban"]!.stringValue}}
    public var productionDateAndTime: String? {get{return applicationIdentifiers["productionDateAndTime"]!.stringValue}}
    public var opticallyReadableSensorIndicator: String? {get{return applicationIdentifiers["opticallyReadableSensorIndicator"]!.stringValue}}
    public var componentPartIdentifier: String? {get{return applicationIdentifiers["componentPartIdentifier"]!.stringValue}}
    public var componentPartIdentifierSerialNumber: Int? {get{return applicationIdentifiers["componentPartIdentifierSerialNumber"]!.intValue}}
    public var softwareVersion: String? {get{return applicationIdentifiers["softwareVersion"]!.stringValue}}
    public var globalModelNumber: String? {get{return applicationIdentifiers["globalModelNumber"]!.stringValue}}
    public var gsrnProvider: String? {get{return applicationIdentifiers["gsrnProvider"]!.stringValue}}
    public var gsrnRecipient: String? {get{return applicationIdentifiers["gsrnRecipient"]!.stringValue}}
    public var serviceRelationInstanceNumber: Int? {get{return applicationIdentifiers["serviceRelationInstanceNumber"]!.intValue}}
    public var paymentSlipReferenceNumber: String? {get{return applicationIdentifiers["paymentSlipReferenceNumber"]!.stringValue}}
    public var itipOfContainedTradeItems: String? {get{return applicationIdentifiers["itipOfContainedTradeItems"]!.stringValue}}
    public var digitalSignature: String? {get{return applicationIdentifiers["digitalSignature"]!.stringValue}}
    public var couponCodeNorthAmerica: String? {get{return applicationIdentifiers["couponCodeNorthAmerica"]!.stringValue}}
    public var loyaltyPoints: Int? {get{return applicationIdentifiers["loyaltyPoints"]!.intValue}}
    public var paperlessCouponCodeNorthAmerica: String? {get{return applicationIdentifiers["paperlessCouponCodeNorthAmerica"]!.stringValue}}
    public var companyInternalInformation1: String? {get{return applicationIdentifiers["companyInternalInformation1"]!.stringValue}}
    public var companyInternalInformation2: String? {get{return applicationIdentifiers["companyInternalInformation2"]!.stringValue}}
    public var companyInternalInformation3: String? {get{return applicationIdentifiers["companyInternalInformation3"]!.stringValue}}
    public var companyInternalInformation4: String? {get{return applicationIdentifiers["companyInternalInformation4"]!.stringValue}}
    public var companyInternalInformation5: String? {get{return applicationIdentifiers["companyInternalInformation5"]!.stringValue}}
    public var companyInternalInformation6: String? {get{return applicationIdentifiers["companyInternalInformation6"]!.stringValue}}
    public var companyInternalInformation7: String? {get{return applicationIdentifiers["companyInternalInformation7"]!.stringValue}}
    public var companyInternalInformation8: String? {get{return applicationIdentifiers["companyInternalInformation8"]!.stringValue}}
    public var companyInternalInformation9: String? {get{return applicationIdentifiers["companyInternalInformation9"]!.stringValue}}
    
    
    
    required override public init() {
        super.init()
        _ = builtInKeys
    }
    
    /** Init barcode with string and parse it */
    required public init(raw: String) {
        super.init()
        _ = builtInKeys
        // Setting Original Data
        self.raw = raw
        // Parsing Barcode
        try? parse()
    }
    
    required public init(raw: String, customApplicationIdentifiers: [String: GS1ApplicationIdentifier]) {
        super.init()
        _ = builtInKeys
        // Setting Original Data
        self.raw = raw
        
        // Adding Custom Application Identifiers
        for ai in customApplicationIdentifiers{
            self.applicationIdentifiers[ai.key] = ai.value
        }
        // Parsing Barcode
        try? parse()
    }
    
    /** Symbology identifiers a scanner can send in front of a GS1 barcode: GS1-128, DataBar, DataMatrix, QR Code and DotCode */
    private static let symbologyIdentifiers = ["]C1", "]e0", "]d2", "]Q3", "]J1"]
    
    /** The raw data without the symbology identifier */
    private var rawWithoutSymbologyIdentifier: String? {
        guard let raw = raw, GS1Barcode.symbologyIdentifiers.contains(where: { raw.hasPrefix($0) }) else { return self.raw }
        return raw.substring(from: 3)
    }
    
    /**
     All values in the order of the barcode. An identifier which appears twice is contained twice.
     Data with an unknown identifier is skipped until the next separator, see issues.
     Empty if the barcode is no GS1 barcode or only a product number.
     */
    public var elements: [GS1Element] {
        return analyzer?.elements ?? []
    }
    
    /**
     Everything which is wrong (errors) or suspicious (warnings) in the barcode, in the order of the barcode.
     Warnings don't make validate() fail. Empty if raw is nil.
     */
    public var issues: [GS1Issue] {
        return analyzer?.issues ?? []
    }
    
    private var analyzer: GS1Analyzer? {
        guard let raw = raw, let data = rawWithoutSymbologyIdentifier else { return nil }
        let builtIn = applicationIdentifiers.filter{ builtInKeys.contains($0.key) }.map{ ObjectIdentifier($0.value) }
        return GS1Analyzer(data: data, hasSymbologyIdentifier: data != raw, identifiers: activeApplicationIdentifiers, builtIn: Set(builtIn))
    }
    
    /**
     All errors of the barcode, or an empty array if it is valid.
     General errors come first, followed by the errors of the content, sorted by the application identifier
     */
    public var validationErrors: [GS1BarcodeErrors.ValidationError] {
        guard let data = rawWithoutSymbologyIdentifier else { return [.barcodeNil] }
        // TODO check for whitespaces
        if raw == "" { return [.barcodeEmpty] }
        
        // A product number (EAN / UPC) is no GS1 barcode, even if it starts like an application identifier
        if GS1Analyzer.isProductNumber(data) && analyzer?.issues.first?.kind == .plainProductNumber { return [.parseUnsucessfull] }
        
        var errors = [GS1BarcodeErrors.ValidationError]()
        // GS1 character set 82: letters, digits and !"%&'()*+,-./:;<=>?_ (# is part of character set 39, used by AI 8010)
        // Umlauts, \ and @ are not part of GS1, but have always been accepted by this library
        if data.replacingOccurrences(of: "\u{1d}", with: "").range(of: ##"^\d+[a-zA-Z0-9!"%&'()*+,\-./:;<=>?_#äöüÄÖÜ\\@]*$"##, options: .regularExpression) == nil {
            errors.append(.unallowedCharacter)
        }
        if !lastParseSuccessfull{
            errors.append(.parseUnsucessfull)
        }
        // Custom application identifiers define their own rules. Sorted, to always return the same order for the same barcode
        for ai in filledApplicationIdentifiers.filter({ builtInKeys.contains($0.key) }).values.sorted(by: { $0.identifier < $1.identifier }) {
            errors += GS1BarcodeValidator.errors(for: ai)
        }
        return errors
    }
    
    /** Validating if the barcode got parsed correctly. Throws the first error, use validationErrors to get all of them **/
    public func validate() throws -> Bool {
        if let error = validationErrors.first {
            throw error
        }
        return true
    }
    
    private func parseApplicationIdentifier(_ ai: GS1ApplicationIdentifier, data: inout String) throws{
        if(data.startsWith(ai.identifier)){
            // This can throw an error! Make sure data setting is like expected
            do{
                try GS1BarcodeParser.parseGS1ApplicationIdentifier(ai, data: data)
                data =  GS1BarcodeParser.reduce(data: data, by: ai)!
            }catch let error{
                // Pass error to calling function
                throw error
            }
        }else{
            print("The data didn't start with the expected Application Identifier \(ai.identifier)")
        }
    }
    
    @available(*, deprecated, message: "Please use the function parse() to parse a barcode")
    /** Temporary function, to allow a smooth transition of the legacy parse function */
    public func tryParse() -> Bool{
        do{
            try parse()
            return true
        }catch{
            return false
        }
        
    }
    
    public func parse() throws{
        self.lastParseSuccessfull = false
        // Values of a previous barcode must not be mixed with the new ones
        applicationIdentifiers.values.forEach{ $0.resetValues() }
        var data = rawWithoutSymbologyIdentifier
        let parsableIdentifiers = activeApplicationIdentifiers
        
        if data != nil{
            while data!.count > 0 {
                // Removing Group Seperator from the beginning of the string
                if(data!.startsWith("\u{1D}")){
                    data = data!.substring(from: 1)
                    // Some scanners send a separator at the end of the barcode
                    if data!.isEmpty { break }
                }
                
                // Checking the AIs by it's identifier and passing it to the Barcode Parser to get the value and cut the data
                var foundOne = false
                for applicationIdentifier in parsableIdentifiers {
                    // Exclude the gtinIndicatorDigit, because it get's added later for the gtin identifier
                    // If could parse ai, continue and do the loop once again
                    // Keep syntax like that! foundOne should and continue should only be set if no error was thrown
                    do{
                        if(data!.startsWith(applicationIdentifier.identifier)){
                            try parseApplicationIdentifier(applicationIdentifier, data: &data!)
                            foundOne = true
                            continue
                        }
                    }catch{
                        foundOne = false
                    }
                    if data!.count == 0 { break }
                    
                }
                
                // If didn't find anything, remove the whole string until the next group seperator
                // Then do one more iteration
                if data!.count != 0 && !foundOne && data!.contains("\u{1D}"){
                    if let index = data!.index(of: "\u{1D}"){
                        data = String(data!.suffix(from: index))
                        foundOne = true
                    }
                }
                
                // If no ai was found return false and keep the lastParseSuccessfull to false -> This will make validate() fail as well
                if !foundOne{
                    throw GS1BarcodeErrors.ParseError.didNotFoundApplicationIdentifier
                }
            }
        }
        self.lastParseSuccessfull = true
    }
}

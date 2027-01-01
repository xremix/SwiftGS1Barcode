# SwiftGS1Barcode
A GS1 Barcode Library and Parser written in Swift

[![Version](https://img.shields.io/github/v/tag/xremix/SwiftGS1Barcode?label=version&color=1b7cb9)](https://github.com/xremix/SwiftGS1Barcode/tags)
[![Language](https://img.shields.io/badge/language-swift%205-1b7cb9.svg)](https://img.shields.io/badge/language-swift%205-1b7cb9.svg)
[![iOS](https://img.shields.io/badge/iOS-15.0%2B-1b7cb9.svg)](https://img.shields.io/badge/iOS-15.0%2B-1b7cb9.svg)
[![macOS](https://img.shields.io/badge/macOS-Yes-1b7cb9.svg)](https://img.shields.io/badge/iOS-9.0%2B-1b7cb9.svg)
[![Linux](https://img.shields.io/badge/Linux-Yes-1b7cb9.svg)](https://img.shields.io/badge/iOS-9.0%2B-1b7cb9.svg)
[![Code Coverage](https://img.shields.io/badge/Code%20Coverage-81%25-green.svg)](https://img.shields.io/badge/Code%20Coverage-81%25-green.svg)
[![GitHub license](https://img.shields.io/badge/license-MIT-blue.svg)](https://raw.githubusercontent.com/xremix/SwiftGS1Barcode/main/LICENSE)
[![Build Status](https://github.com/xremix/SwiftGS1Barcode/actions/workflows/ci.yml/badge.svg)](https://github.com/xremix/SwiftGS1Barcode/actions/workflows/ci.yml)

A Library to parse GS1 Barcode strings into a object and allows an easy access to the properties that a GS1 Barcode can have.  
All GS1 Application Identifiers are supported and it can be easily extended on the fly to support any identifier needed.

**Contributions are most welcome.**

You can add it to your project with the Swift Package Manager.

## Getting started
Parsing is as simple as

```Swift
import SwiftGS1Barcode
// ...
let barcode = GS1Barcode(raw: "01101234670417243002\u{1D}1721103110S123456")

barcode.gtin // "10123467041724"
barcode.countOfItems // 2
barcode.expirationDate // 31.10.2021
barcode.lotNumber // "S123456"
```

Use `validate()` to check if the barcode is valid. It throws an error if the barcode could not be parsed, or if the content is wrong (e.g. the check digit of the GTIN).

```Swift
do {
    _ = try barcode.validate()
} catch GS1BarcodeErrors.ValidationError.invalidCheckDigit(let identifier) {
    print("Wrong check digit in application identifier \(identifier)")
} catch {
    print("Invalid barcode: \(error)")
}
```

`validate()` stops at the first error. Use `validationErrors` to get all of them. The array is empty if the barcode is valid.

```Swift
let barcode = GS1Barcode(raw: "011234567890123417251345")
barcode.validationErrors // [.invalidCheckDigit(identifier: "01"), .invalidValue(identifier: "17")]
```

### Elements and issues

`elements` contains all values in the order of the barcode, including duplicates. Data with an unknown identifier is skipped until the next separator.

`issues` contains everything which is wrong (errors) or suspicious (warnings), also in the order of the barcode. It contains no texts, so your app can translate them.

```Swift
let barcode = GS1Barcode(raw: "010123456789012317261345")
for issue in barcode.issues {
    switch issue.kind {
    case .checkDigit(let expected, _):
        print("(\(issue.identifier!)) check digit should be \(expected)")
    case .invalidDate:
        print("(\(issue.identifier!)) \(issue.value!) is not a date")
    default:
        print(issue.kind)
    }
}
```

| Severity | Kind | Meaning |
|----|----|----|
| error | `notGS1` | No GS1 barcode at all |
| error | `plainProductNumber` | 8, 12, 13 or 14 digits with a valid check digit (EAN / UPC) |
| error | `unknownIdentifier` | No application identifier matches |
| error | `length`, `checkDigit`, `invalidDate`, `invalidCharacter` | The value is wrong |
| warning | `missingSeparator` | A date seems to be part of a lot or serial number |
| warning | `repeated` | Same identifier with different values |
| warning | `dateOrder` | Expiration or best before date is before the production date |

Warnings don't make `validate()` fail. `issues` is stricter than `validate()` about characters: `validate()` still accepts umlauts, `\` and `@`.

Since 1.2.0 a plain product number like `4006381333931` is no valid GS1 barcode anymore.

#### Advanced Usage

To separate the parsing from initializing I'd recommend a code like

```Swift
import SwiftGS1Barcode
// ...
let barcode = GS1Barcode()
barcode.raw = "01101234670417243002\u{1D}1721103110S123456"
try barcode.parse()
```

To parse **custom Application Identifiers** use the following code

```Swift
import SwiftGS1Barcode
// ...
let barcode = GS1Barcode()
barcode.applicationIdentifiers["custom1"] = GS1ApplicationIdentifier("90", length: 30, type: .AlphaNumeric, dynamicLength: true)
barcode.raw = "90HelloWorld\u{1D}01101234670417243002\u{1D}1721103110S123456"
try barcode.parse()
barcode.applicationIdentifiers["custom1"]?.stringValue // "HelloWorld"
```
To see some samples, of how to set up Application Identifiers check out the [GS1Barcode Class](https://github.com/xremix/SwiftGS1Barcode/blob/main/SwiftGS1Barcode/GS1Barcode.swift#L19)

### Available Properties
The following properties are currently supported:


| ID | Application Identifier | Experimental Support |
|----|:-------------:|:-------------:|
| 00 | serialShippingContainerCode | No |
| 01 | gtin | No |
| 02 | gtinOfContainedTradeItems | No |
| 10 | lotNumber | No |
| 11 | productionDate | No |
| 12 | dueDate | No |
| 13 | packagingDate | No |
| 15 | bestBeforeDate | No |
| 16 | sellByDate | No |
| 17 | expirationDate | No |
| 20 | productVariant | No |
| 21 | serialNumber | No |
| 22 | consumerProductVariant | No |
| 30 | countOfItems | No |
| 37 | numberOfUnitsContained | No |
| 310n | productWeightInKg | No |
| 311n | lengthInMeters | No |
| 312n | widthInMeters | No |
| 313n | heightInMeters | No |
| 314n | areaInSquareMeters | No |
| 315n | netVolumeInLiters | No |
| 316n | netVolumeInCubicMeters | No |
| 320n | netWeightInPounds | No |
| 330n | grossWeightInKg | No |
| 340n | grossWeightInPounds | No |
| 240 | additionalProductIdentification | No |
| 241 | customerPartNumber | No |
| 242 | madeToOrderVariationNumber | No |
| 250 | secondarySerialNumber | No |
| 251 | referenceToSourceEntity | No |
| 390n | amountPayable | No |
| 391n | amountPayableWithISO | No |
| 392n | priceSingleMonetaryArea | No |
| 393n | priceAndISO | No |
| 394n | percentageDiscount | No |
| 395n | pricePerUOM | No |
| 400 | orderNumber | No |
| 401 | consignmentNumber | No |
| 402 | shipmentIdentificationNumber | No |
| 403 | routingCode | No |
| 410 | shipToLocationGLN | No |
| 411 | billToGLN | No |
| 412 | purchaseFromGLN | No |
| 413 | shipForLocationGLN | No |
| 414 | physicalLocationGLN | No |
| 415 | payToGLN | No |
| 416 | productionOrServiceLocationGLN | No |
| 417 | partyGLN | No |
| 420 | shipToPostalCode | No |
| 421 | shipToPostalCodeWithCountry | No |
| 422 | countryOfOrigin | No |
| 423 | countriesOfInitialProcessing | No |
| 424 | countryOfProcessing | No |
| 425 | countriesOfDisassembly | No |
| 426 | countryOfFullProcessing | No |
| 427 | originSubdivision | No |
| 7003 | expirationDateTime | No |
| 710 | nhrnPZN | No |
| 711 | nhrnCIP | No |
| 712 | nhrnCN | No |
| 713 | nhrnDRN | No |
| 714 | nhrnAIM | No |
| 715 | nhrnNDC | No |
| 716 | nhrnAIC | No |
| 717 | nhrnSRN | No |
| 8200 | extendedPackagingURL | No |
| 90 | informationMutuallyAgreed | No |
| 03 | madeToOrderGTIN | No |
| 4330 | maxTemperatureFahrenheit | No |
| 4331 | maxTemperatureCelsius | No |
| 4332 | minTemperatureFahrenheit | No |
| 4333 | minTemperatureCelsius | No |
| 7011 | testByDateTime | No |
| 7041 | ufrgtUnitType | No |
| 7230 | certificationReference1 | No |
| 7231 | certificationReference2 | No |
| 7232 | certificationReference3 | No |
| 7233 | certificationReference4 | No |
| 7234 | certificationReference5 | No |
| 7235 | certificationReference6 | No |
| 7236 | certificationReference7 | No |
| 7237 | certificationReference8 | No |
| 7238 | certificationReference9 | No |
| 7239 | certificationReference10 | No |
| 7241 | aidcMediaType | No |
| 7242 | versionControlNumber | No |
| 7250 | dateOfBirth | No |
| 7251 | dateOfBirthWithTime | No |
| 7252 | biologicalSex | No |
| 7253 | familyName | No |
| 7254 | givenName | No |
| 7255 | nameSuffix | No |
| 7256 | fullName | No |
| 7257 | personalAddress | No |
| 7258 | birthSequence | No |
| 7259 | babyGivenName | No |
| 8014 | manufacturersUniqueDeviceIdentifier | No |
| 8040 | imei | No |
| 8041 | imei2 | No |
| 8042 | esimIdentifier | No |
| 8043 | psimIdentifier | No |
| 235 | thirdPartyControlledSerialNumber | No |
| 243 | packagingComponentNumber | No |
| 253 | globalDocumentTypeIdentifier | No |
| 254 | glnExtensionComponent | No |
| 255 | globalCouponNumber | No |
| 321n | lengthInInches | No |
| 322n | lengthInFeet | No |
| 323n | lengthInYards | No |
| 324n | widthInInches | No |
| 325n | widthInFeet | No |
| 326n | widthInYards | No |
| 327n | heightInInches | No |
| 328n | heightInFeet | No |
| 329n | heightInYards | No |
| 331n | logisticLengthInMeters | No |
| 332n | logisticWidthInMeters | No |
| 333n | logisticHeightInMeters | No |
| 334n | logisticAreaInSquareMeters | No |
| 335n | logisticVolumeInLiters | No |
| 336n | logisticVolumeInCubicMeters | No |
| 337n | kilogramsPerSquareMeter | No |
| 341n | logisticLengthInInches | No |
| 342n | logisticLengthInFeet | No |
| 343n | logisticLengthInYards | No |
| 344n | logisticWidthInInches | No |
| 345n | logisticWidthInFeet | No |
| 346n | logisticWidthInYards | No |
| 347n | logisticHeightInInches | No |
| 348n | logisticHeightInFeet | No |
| 349n | logisticHeightInYards | No |
| 350n | areaInSquareInches | No |
| 351n | areaInSquareFeet | No |
| 352n | areaInSquareYards | No |
| 353n | logisticAreaInSquareInches | No |
| 354n | logisticAreaInSquareFeet | No |
| 355n | logisticAreaInSquareYards | No |
| 356n | netWeightInTroyOunces | No |
| 357n | netWeightInOunces | No |
| 360n | netVolumeInQuarts | No |
| 361n | netVolumeInGallons | No |
| 362n | logisticVolumeInQuarts | No |
| 363n | logisticVolumeInGallons | No |
| 364n | netVolumeInCubicInches | No |
| 365n | netVolumeInCubicFeet | No |
| 366n | netVolumeInCubicYards | No |
| 367n | logisticVolumeInCubicInches | No |
| 368n | logisticVolumeInCubicFeet | No |
| 369n | logisticVolumeInCubicYards | No |
| 4300 | shipToCompanyName | No |
| 4301 | shipToContactName | No |
| 4302 | shipToAddressLine1 | No |
| 4303 | shipToAddressLine2 | No |
| 4304 | shipToSuburb | No |
| 4305 | shipToLocality | No |
| 4306 | shipToRegion | No |
| 4307 | shipToCountryCode | No |
| 4308 | shipToTelephoneNumber | No |
| 4309 | shipToGeoLocation | No |
| 4310 | returnToCompanyName | No |
| 4311 | returnToContactName | No |
| 4312 | returnToAddressLine1 | No |
| 4313 | returnToAddressLine2 | No |
| 4314 | returnToSuburb | No |
| 4315 | returnToLocality | No |
| 4316 | returnToRegion | No |
| 4317 | returnToCountryCode | No |
| 4318 | returnToPostalCode | No |
| 4319 | returnToTelephoneNumber | No |
| 4320 | serviceCodeDescription | No |
| 4321 | dangerousGoodsFlag | No |
| 4322 | authorityToLeaveFlag | No |
| 4323 | signatureRequiredFlag | No |
| 4324 | notBeforeDeliveryDateTime | No |
| 4325 | notAfterDeliveryDateTime | No |
| 4326 | releaseDate | No |
| 7001 | nsnNatoStockNumber | No |
| 7002 | meatCarcassCuts | No |
| 7004 | activePotency | No |
| 7005 | catchArea | No |
| 7006 | firstFreezeDate | No |
| 7007 | harvestDate | No |
| 7008 | speciesForFisheryPurposes | No |
| 7009 | fishingGearType | No |
| 7010 | productionMethod | No |
| 7020 | refurbishmentLotID | No |
| 7021 | functionalStatus | No |
| 7022 | revisionStatus | No |
| 7023 | giaiOfAssembly | No |
| 7030 | processorApproval0 | No |
| 7031 | processorApproval1 | No |
| 7032 | processorApproval2 | No |
| 7033 | processorApproval3 | No |
| 7034 | processorApproval4 | No |
| 7035 | processorApproval5 | No |
| 7036 | processorApproval6 | No |
| 7037 | processorApproval7 | No |
| 7038 | processorApproval8 | No |
| 7039 | processorApproval9 | No |
| 7040 | uicWithExtension | No |
| 7240 | protocolIdentifier | No |
| 8001 | rollProducts | No |
| 8002 | cellularMobileTelephoneIdentifier | No |
| 8003 | globalReturnableAssetIdentifier | No |
| 8004 | globalIndividualAssetIdentifier | No |
| 8005 | pricePerUnitOfMeasure | No |
| 8006 | itip | No |
| 8007 | iban | No |
| 8008 | productionDateAndTime | No |
| 8009 | opticallyReadableSensorIndicator | No |
| 8010 | componentPartIdentifier | No |
| 8011 | componentPartIdentifierSerialNumber | No |
| 8012 | softwareVersion | No |
| 8013 | globalModelNumber | No |
| 8017 | gsrnProvider | No |
| 8018 | gsrnRecipient | No |
| 8019 | serviceRelationInstanceNumber | No |
| 8020 | paymentSlipReferenceNumber | No |
| 8026 | itipOfContainedTradeItems | No |
| 8030 | digitalSignature | No |
| 8110 | couponCodeNorthAmerica | No |
| 8111 | loyaltyPoints | No |
| 8112 | paperlessCouponCodeNorthAmerica | No |
| 91 | companyInternalInformation1 | No |
| 92 | companyInternalInformation2 | No |
| 93 | companyInternalInformation3 | No |
| 94 | companyInternalInformation4 | No |
| 95 | companyInternalInformation5 | No |
| 96 | companyInternalInformation6 | No |
| 97 | companyInternalInformation7 | No |
| 98 | companyInternalInformation8 | No |
| 99 | companyInternalInformation9 | No |


*Experimental Support means that these are getting parsed, but there are no getter for this. You can get the value by calling e.g.* `myGs1Barcode.applicationIdentifiers["additionalProductIdentification"]`. *Also the implementation can change if any parsing issues come up.*

You can add custom application identifiers by adding them to the key / value dictionary:
```Swift
let barcode = GS1Barcode()
barcode.applicationIdentifiers["custom1"] = GS1ApplicationIdentifier("90", length: 30, type: .AlphaNumeric, dynamicLength: true)
```
They'll automatically get parsed by the `parse()` function.  
**You can also simply contribute by yourself and add them to the `GS1BarcodeParser.swift` class**, or open an [issue](https://github.com/xremix/SwiftGS1Barcode/issues/new) if there is something missing for you.

## Installation

### Swift Package Manager (recommended)

Open your project in Xcode, click *File -> Add Package Dependencies...* and enter `https://github.com/xremix/SwiftGS1Barcode.git`

### CocoaPods
CocoaPods is no longer supported. The last version published there is 0.6.7, please use the Swift Package Manager instead.

### Manually
You can add the project as a git `submodule`. Simply drag the `SwiftGS1Barcode.xcodeproj` file into your Xcode project.  
**Don't forget to add the framework in your application target**

## Resources
A couple of resources, used for this project.

#### GS1 parsing
https://www.gs1.org/docs/barcodes/GS1_General_Specifications.pdf
https://www.activebarcode.de/codes/ean128_ucc128_ai.html
https://www.gs1.at/fileadmin/user_upload/Liste_GS1_Austria_Application_Identifier.pdf

![Analytics](https://ga-beacon.appspot.com/UA-40522413-9/SwiftGS1Barcode/readme?pixel)

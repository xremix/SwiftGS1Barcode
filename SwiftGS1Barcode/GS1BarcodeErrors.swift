//
//  GS1BarcodeErrors.swift
//  SwiftGS1Barcode
//
//  Created by Toni Hoffmann on 06.03.18.
//  Copyright © 2018 Toni Hoffmann. All rights reserved.
//

import Foundation

public class GS1BarcodeErrors: NSObject {
    /** Error cases for Barcode Parser */
    public enum ParseError: Error {
        case dataDoesNotStartWithAIIdentifier(data: String)
        case emptyData
        case notEnoughData
        // GS1 Barcode
        case didNotFoundApplicationIdentifier
    }
    public enum ValidationError: Error, Equatable{
        case parseUnsucessfull
        case barcodeNil
        case barcodeEmpty
        case unallowedCharacter
        /** The value is empty or shorter than GS1 defines it */
        case invalidLength(identifier: String)
        /** The value contains letters where only digits are allowed or is not an existing date */
        case invalidValue(identifier: String)
        /** The check digit (e.g. of a GTIN) is wrong */
        case invalidCheckDigit(identifier: String)
    }
}

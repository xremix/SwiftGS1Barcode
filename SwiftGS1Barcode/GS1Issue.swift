//
//  GS1Issue.swift
//  SwiftGS1Barcode
//
//  Copyright © 2027 Toni Hoffmann. All rights reserved.
//

import Foundation

/** Something which is wrong or suspicious in a barcode. Contains no texts, translating is up to the app */
public struct GS1Issue: Equatable {
    public enum Severity {
        /** The barcode is not a valid GS1 barcode */
        case error
        /** The barcode is formally valid, but its content is suspicious */
        case warning
    }

    public enum Kind: Equatable {
        // MARK: Errors
        /** The data is no GS1 barcode at all */
        case notGS1
        /** Only a product number (EAN / UPC), without application identifiers */
        case plainProductNumber
        /** No application identifier matches. rest is the data up to the next separator */
        case unknownIdentifier(rest: String)
        /** Number of characters of the value. expected is nil if there is no fixed number */
        case length(expected: Int?, actual: Int)
        case invalidDate
        case invalidCharacter
        case checkDigit(expected: Int, actual: Int)
        // MARK: Warnings
        /** A separator is probably missing, swallowed is the date which became part of the value */
        case missingSeparator(swallowed: String)
        /** The same identifier appears with different values */
        case repeated(values: [String])
        /** The expiration or best before date is before the production date */
        case dateOrder
    }

    public let kind: Kind
    public let severity: Severity
    public let identifier: String?
    public let value: String?
    /** Position in GS1Barcode.elements, nil if the issue doesn't belong to an element */
    public let elementIndex: Int?
}

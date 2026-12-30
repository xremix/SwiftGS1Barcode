//
//  GS1BarcodeValidator.swift
//  SwiftGS1Barcode
//
//  Created by Toni Hoffmann on 30.12.26.
//  Copyright © 2026 Toni Hoffmann. All rights reserved.
//

import Foundation

/** Checks the parsed content of the built-in application identifiers against the GS1 definitions */
struct GS1BarcodeValidator {
    /** Position of the check digit. The digits in front of it are used for the calculation */
    private static let checkDigitPositions: [String: Int] = [
        "00": 18, "01": 14, "02": 14, "03": 14,
        "253": 13, "255": 13, "402": 17,
        "410": 13, "411": 13, "412": 13, "413": 13, "414": 13, "415": 13, "416": 13, "417": 13,
        "8003": 14, "8006": 14, "8017": 18, "8018": 18, "8026": 14
    ]
    
    /** Identifiers which are stored as string (e.g. to keep leading zeros), but only allow digits */
    private static let numericIdentifiers: Set<String> = [
        "00", "01", "02", "03", "20", "37", "242", "255", "402",
        "410", "411", "412", "413", "414", "415", "416", "417",
        "422", "423", "424", "425", "426", "4309", "4324", "4325",
        "7001", "7003", "7007", "7011", "7241", "7250", "7251",
        "8001", "8006", "8008", "8017", "8018", "8026", "8040", "8041", "8042", "8043"
    ]
    
    static func validate(_ ai: GS1ApplicationIdentifier) throws {
        guard let value = ai.rawValue else { return }
        
        // Too long values can't occur, as the parser cuts them
        if value.isEmpty || (!ai.dynamicLength && value.count != ai.maxLength) {
            throw GS1BarcodeErrors.ValidationError.invalidLength(identifier: ai.identifier)
        }
        
        let isNumeric = ai.type == .Numeric || ai.type == .NumericDouble || ai.type == .Date || numericIdentifiers.contains(ai.identifier)
        if isNumeric && !containsOnlyDigits(value) {
            throw GS1BarcodeErrors.ValidationError.invalidValue(identifier: ai.identifier)
        }
        if ai.type == .Date && ai.dateValue == nil {
            throw GS1BarcodeErrors.ValidationError.invalidValue(identifier: ai.identifier)
        }
        
        if let position = checkDigitPositions[ai.identifier] {
            if value.count < position {
                throw GS1BarcodeErrors.ValidationError.invalidLength(identifier: ai.identifier)
            }
            if !hasValidCheckDigit(value.substring(to: position)) {
                throw GS1BarcodeErrors.ValidationError.invalidCheckDigit(identifier: ai.identifier)
            }
        }
    }
    
    /** GS1 check digit (modulo 10): Digits are weighted alternating with 3 and 1, starting with 3 next to the check digit */
    static func hasValidCheckDigit(_ value: String) -> Bool {
        guard value.count > 1, containsOnlyDigits(value) else { return false }
        let digits = value.compactMap{ Int(String($0)) }
        let sum = digits.dropLast().reversed().enumerated().reduce(0){ $0 + $1.element * ($1.offset % 2 == 0 ? 3 : 1) }
        return (10 - sum % 10) % 10 == digits.last
    }
    
    private static func containsOnlyDigits(_ value: String) -> Bool {
        return value.utf8.allSatisfy{ $0 >= 48 && $0 <= 57 }
    }
}

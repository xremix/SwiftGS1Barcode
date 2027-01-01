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
    static let checkDigitPositions: [String: Int] = [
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
    
    /** Returns all errors of the application identifier. Follow-up errors are left out, e.g. a GTIN that is too short is not reported with a wrong check digit as well */
    static func errors(for ai: GS1ApplicationIdentifier) -> [GS1BarcodeErrors.ValidationError] {
        guard let value = ai.rawValue else { return [] }
        var errors = [GS1BarcodeErrors.ValidationError]()
        
        // Too long values can't occur, as the parser cuts them
        let hasValidLength = !value.isEmpty && (ai.dynamicLength || value.count == ai.maxLength)
        if !hasValidLength {
            errors.append(.invalidLength(identifier: ai.identifier))
        }
        
        let isNumeric = self.isNumeric(ai)
        let hasValidCharacters = !isNumeric || containsOnlyDigits(value)
        if !hasValidCharacters || (hasValidLength && ai.type == .Date && ai.dateValue == nil) {
            errors.append(.invalidValue(identifier: ai.identifier))
        }
        
        if hasValidLength, let position = checkDigitPositions[ai.identifier] {
            if value.count < position {
                errors.append(.invalidLength(identifier: ai.identifier))
            } else if hasValidCharacters && !hasValidCheckDigit(value.substring(to: position)) {
                errors.append(.invalidCheckDigit(identifier: ai.identifier))
            }
        }
        return errors
    }
    
    static func isNumeric(_ ai: GS1ApplicationIdentifier) -> Bool {
        return ai.type == .Numeric || ai.type == .NumericDouble || ai.type == .Date || numericIdentifiers.contains(ai.identifier)
    }
    
    /** GS1 check digit (modulo 10): Digits are weighted alternating with 3 and 1, starting with 3 next to the check digit */
    static func hasValidCheckDigit(_ value: String) -> Bool {
        guard value.count > 1, containsOnlyDigits(value) else { return false }
        return checkDigit(for: value.dropLast()) == value.last?.wholeNumberValue
    }
    
    /** The check digit which belongs behind the passed digits, nil if they aren't digits */
    static func checkDigit<S: StringProtocol>(for value: S) -> Int? {
        guard !value.isEmpty, containsOnlyDigits(value) else { return nil }
        let sum = value.utf8.reversed().enumerated().reduce(0){ $0 + Int($1.element - 48) * ($1.offset % 2 == 0 ? 3 : 1) }
        return (10 - sum % 10) % 10
    }
    
    static func containsOnlyDigits<S: StringProtocol>(_ value: S) -> Bool {
        return value.utf8.allSatisfy{ $0 >= 48 && $0 <= 57 }
    }
}

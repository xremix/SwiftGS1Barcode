//
//  GS1Analyzer.swift
//  SwiftGS1Barcode
//
//  Copyright © 2027 Toni Hoffmann. All rights reserved.
//

import Foundation

/** Splits a barcode into its elements and collects everything which is wrong or suspicious */
struct GS1Analyzer {
    private static let separator: Character = "\u{1D}"

    private static let allowedCharacters = Set("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!\"%&'()*+,-./:;<=>?_#")

    private(set) var elements = [GS1Element]()
    private(set) var issues = [GS1Issue]()

    /** The application identifier of each element */
    private var definitions = [GS1ApplicationIdentifier]()
    private var isBuiltIn = [Bool]()
    /** Segments without a known identifier, with the number of elements in front of them */
    private var unknownSegments = [(position: Int, rest: String)]()

    /**
     - parameter data: The barcode without symbology identifier
     - parameter hasSymbologyIdentifier: A symbology identifier tells that the data are GS1 element strings
     */
    init(data: String, hasSymbologyIdentifier: Bool, identifiers: [GS1ApplicationIdentifier], builtIn: Set<ObjectIdentifier>) {
        split(data, identifiers: identifiers, builtIn: builtIn)

        if !hasSymbologyIdentifier && GS1Analyzer.isProductNumber(data) && !isBuiltIn.contains(false) {
            elements = []
            issues = [GS1Analyzer.generalError(.plainProductNumber)]
        } else if elements.isEmpty {
            issues = [GS1Analyzer.generalError(.notGS1)]
        } else {
            collectIssues()
        }
    }

    /** 8, 12, 13 or 14 digits with a valid check digit and without separator */
    static func isProductNumber(_ data: String) -> Bool {
        return [8, 12, 13, 14].contains(data.count) && GS1BarcodeValidator.hasValidCheckDigit(data)
    }

    // MARK: Splitting

    private mutating func split(_ data: String, identifiers: [GS1ApplicationIdentifier], builtIn: Set<ObjectIdentifier>) {
        // Longest identifier first, in case a custom identifier starts like another one
        let identifiers = identifiers
            .filter{ !$0.identifier.isEmpty }
            .sorted{ ($0.identifier.count, $1.identifier) > ($1.identifier.count, $0.identifier) }
        var rest = Substring(data)

        while true {
            rest = rest.drop(while: { $0 == GS1Analyzer.separator })
            if rest.isEmpty { break }

            let segment = rest.prefix(while: { $0 != GS1Analyzer.separator })
            guard let ai = identifiers.first(where: { segment.hasPrefix($0.identifier) }) else {
                unknownSegments.append((elements.count, String(segment)))
                rest = rest.dropFirst(segment.count)
                continue
            }

            var value = segment.dropFirst(ai.identifier.count)
            let maxLength = ai.maxLength + GS1Analyzer.prefixLength(of: ai)
            // A too long value with variable length is kept as a whole, as it is unknown where it should end
            if !ai.dynamicLength {
                value = value.prefix(maxLength)
            }
            rest = rest.dropFirst(ai.identifier.count + value.count)

            elements.append(GS1Element(identifier: ai.identifier, value: String(value), endsWithSeparator: rest.first == GS1Analyzer.separator))
            definitions.append(ai)
            isBuiltIn.append(builtIn.contains(ObjectIdentifier(ai)))
        }
    }

    /** Characters in front of the actual value: decimal places indicator and ISO currency code */
    private static func prefixLength(of ai: GS1ApplicationIdentifier) -> Int {
        guard ai.type == .NumericDouble else { return 0 }
        return ai.identifier == "391" || ai.identifier == "393" ? 4 : 1
    }

    // MARK: Issues

    private static func generalError(_ kind: GS1Issue.Kind) -> GS1Issue {
        return GS1Issue(kind: kind, severity: .error, identifier: nil, value: nil, elementIndex: nil)
    }

    private func issue(_ kind: GS1Issue.Kind, _ severity: GS1Issue.Severity, at index: Int) -> GS1Issue {
        return GS1Issue(kind: kind, severity: severity, identifier: elements[index].identifier, value: elements[index].value, elementIndex: index)
    }

    /** Collects the issues in the order of the barcode, errors of an element in front of its warnings */
    private mutating func collectIssues() {
        let errors = elements.indices.map{ contentErrors(at: $0) }
        var warnings = [[GS1Issue]](repeating: [], count: elements.count)

        for found in [missingSeparators(), repeatedIdentifiers(), dateOrder()].joined() {
            warnings[found.elementIndex!].append(found)
        }

        for position in 0...elements.count {
            issues += unknownSegments.filter{ $0.position == position }.map{ GS1Analyzer.generalError(.unknownIdentifier(rest: $0.rest)) }
            if position < elements.count {
                issues += errors[position] + warnings[position]
            }
        }
    }

    /** Follow-up errors are left out, e.g. a GTIN that is too short is not reported with a wrong check digit as well */
    private func contentErrors(at index: Int) -> [GS1Issue] {
        let ai = definitions[index]
        let value = elements[index].value
        let hasValidCharacters = value.allSatisfy{ GS1Analyzer.allowedCharacters.contains($0) }

        // Custom application identifiers define their own rules
        guard isBuiltIn[index] else {
            return hasValidCharacters ? [] : [issue(.invalidCharacter, .error, at: index)]
        }

        var kinds = [GS1Issue.Kind]()
        let prefixLength = GS1Analyzer.prefixLength(of: ai)
        let maxLength = ai.maxLength + prefixLength
        let isTooShort = ai.dynamicLength ? value.count <= prefixLength : value.count < maxLength
        let isTooLong = value.count > maxLength
        if isTooShort {
            kinds.append(.length(expected: ai.dynamicLength ? nil : maxLength, actual: value.count))
        } else if isTooLong {
            kinds.append(.length(expected: maxLength, actual: value.count))
        }

        // The currency code is numeric as well, so the whole value of a numeric identifier has to be digits
        let isNumeric = GS1BarcodeValidator.isNumeric(ai)
        if !hasValidCharacters || (isNumeric && !GS1BarcodeValidator.containsOnlyDigits(value)) {
            kinds.append(.invalidCharacter)
        } else if !isTooShort && !isTooLong {
            if ai.type == .Date && GS1BarcodeParser.date(from: value) == nil {
                kinds.append(.invalidDate)
            }
            if let position = GS1BarcodeValidator.checkDigitPositions[ai.identifier] {
                if value.count < position {
                    kinds.append(.length(expected: position, actual: value.count))
                } else {
                    let number = value.prefix(position)
                    if let expected = GS1BarcodeValidator.checkDigit(for: number.dropLast()),
                       let actual = number.last?.wholeNumberValue, expected != actual {
                        kinds.append(.checkDigit(expected: expected, actual: actual))
                    }
                }
            }
        }
        return kinds.map{ issue($0, .error, at: index) }
    }

    private func missingSeparators() -> [GS1Issue] {
        return elements.indices.compactMap{ index in
            let element = elements[index]
            guard isBuiltIn[index], ["10", "21"].contains(element.identifier), !element.endsWithSeparator, element.value.count > 9 else { return nil }
            let end = String(element.value.suffix(8))
            guard ["17", "15", "11"].contains(String(end.prefix(2))),
                  GS1BarcodeValidator.containsOnlyDigits(end),
                  GS1BarcodeParser.date(from: String(end.suffix(6))) != nil else { return nil }
            return issue(.missingSeparator(swallowed: end), .warning, at: index)
        }
    }

    /** Reported once per identifier, at the first value which differs */
    private func repeatedIdentifiers() -> [GS1Issue] {
        var found = [GS1Issue]()
        var values = [String: [String]]()
        var firstDifference = [String: Int]()
        for (index, element) in elements.enumerated() where !(values[element.identifier]?.contains(element.value) ?? false) {
            values[element.identifier, default: []].append(element.value)
            if values[element.identifier]!.count == 2 {
                firstDifference[element.identifier] = index
            }
        }
        for (identifier, index) in firstDifference {
            found.append(issue(.repeated(values: values[identifier]!), .warning, at: index))
        }
        return found
    }

    /** The expiration date, otherwise the best before date, must not be before the production date */
    private func dateOrder() -> [GS1Issue] {
        func firstDate(_ identifier: String) -> (index: Int, date: Date)? {
            for index in elements.indices where isBuiltIn[index] && elements[index].identifier == identifier {
                if let date = GS1BarcodeParser.date(from: elements[index].value) {
                    return (index, date)
                }
            }
            return nil
        }
        guard let production = firstDate("11"),
              let end = firstDate("17") ?? firstDate("15"),
              end.date < production.date else { return [] }
        return [issue(.dateOrder, .warning, at: end.index)]
    }
}

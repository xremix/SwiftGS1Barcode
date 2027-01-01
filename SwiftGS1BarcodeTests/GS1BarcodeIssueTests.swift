//
//  GS1BarcodeIssueTests.swift
//  SwiftGS1Barcode
//
//  Copyright © 2027 Toni Hoffmann. All rights reserved.
//

import XCTest

@testable import SwiftGS1Barcode

class GS1BarcodeIssueTests: GS1BarcodeParserXCTestCase {
    private func issues(_ raw: String) -> [GS1Issue] {
        return GS1Barcode(raw: raw).issues
    }

    private func kinds(_ raw: String) -> [GS1Issue.Kind] {
        return issues(raw).map{ $0.kind }
    }

    private func assertFinds(_ raw: String, _ kind: GS1Issue.Kind, identifier: String?, severity: GS1Issue.Severity = .error, line: UInt = #line) {
        let found = issues(raw)
        XCTAssertTrue(found.contains{ $0.kind == kind && $0.identifier == identifier && $0.severity == severity }, "\(found)", line: line)
    }

    // MARK: Elements

    func testElementsKeepOrderAndDuplicates() {
        let barcode = GS1Barcode(raw: "10B\u{1D}0110123467041724\u{1D}10A\u{1D}")
        XCTAssertEqual(barcode.elements, [
            GS1Element(identifier: "10", value: "B", endsWithSeparator: true),
            GS1Element(identifier: "01", value: "10123467041724", endsWithSeparator: true),
            GS1Element(identifier: "10", value: "A", endsWithSeparator: true)
        ])
    }

    func testElementsKeepDecimalPlacesAndCurrency() {
        let barcode = GS1Barcode(raw: "]C101101234670417243103001250391297812345")
        XCTAssertEqual(barcode.elements.map{ $0.value }, ["10123467041724", "3001250", "297812345"])
        XCTAssertEqual(barcode.elements.map{ $0.identifier }, ["01", "310", "391"])
    }

    func testElementsWithoutRaw() {
        XCTAssertEqual(GS1Barcode().elements, [])
        XCTAssertEqual(GS1Barcode().issues, [])
    }

    // MARK: Errors

    func testUnknownIdentifier() {
        assertFinds("011012346704172410ABC\u{1D}ZZ9", .unknownIdentifier(rest: "ZZ9"), identifier: nil)
    }

    func testErrorsBehindUnknownIdentifier() {
        let raw = "011012346704172410ABC\u{1D}ZZ9\u{1D}17261345"
        XCTAssertEqual(kinds(raw), [.unknownIdentifier(rest: "ZZ9"), .invalidDate])
        XCTAssertEqual(GS1Barcode(raw: raw).elements.map{ $0.identifier }, ["01", "10", "17"])
    }

    func testInvalidCharacter() {
        assertFinds("011012346704172410Ä1", .invalidCharacter, identifier: "10")
    }

    func testPlainProductNumber() {
        for raw in ["4006381333931", "96385074", "036000291452", "10123467041724"] {
            XCTAssertEqual(kinds(raw), [.plainProductNumber], raw)
            XCTAssertEqual(GS1Barcode(raw: raw).elements, [], raw)
            XCTAssertThrowsError(try GS1Barcode(raw: raw).validate(), raw)
        }
        // With a wrong check digit or a separator it is not a product number
        XCTAssertNotEqual(kinds("4006381333932"), [.plainProductNumber])
        XCTAssertNotEqual(kinds("4006381333931\u{1D}"), [.plainProductNumber])
    }

    func testNotGS1() {
        XCTAssertEqual(kinds("Hello World"), [.notGS1])
        XCTAssertEqual(kinds(""), [.notGS1])
    }

    func testTwoErrors() {
        XCTAssertEqual(issues("010123456789012317261345"), [
            GS1Issue(kind: .checkDigit(expected: 8, actual: 3), severity: .error, identifier: "01", value: "01234567890123", elementIndex: 0),
            GS1Issue(kind: .invalidDate, severity: .error, identifier: "17", value: "261345", elementIndex: 1)
        ])
    }

    func testLength() {
        XCTAssertEqual(kinds("011234"), [.length(expected: 14, actual: 4)])
        XCTAssertEqual(kinds("3103"), [.length(expected: 7, actual: 1)])
        XCTAssertTrue(kinds("011012346704172410123456789012345678901").contains(.length(expected: 20, actual: 21)))
        XCTAssertTrue(kinds("011012346704172410").contains(.length(expected: nil, actual: 0)))
    }

    // MARK: Warnings

    func testMissingSeparator() {
        assertFinds("011012346704172410ABC17261231", .missingSeparator(swallowed: "17261231"), identifier: "10", severity: .warning)
        XCTAssertEqual(kinds("011012346704172410ABC17261231\u{1D}"), [])
        XCTAssertEqual(kinds("011012346704172410ABC17261345"), [])
        // Too short to have swallowed a date
        XCTAssertEqual(kinds("01101234670417241017261231"), [])
    }

    func testRepeated() {
        assertFinds("01101234670417240104001234567891", .repeated(values: ["10123467041724", "04001234567891"]), identifier: "01", severity: .warning)
        XCTAssertEqual(kinds("01101234670417240110123467041724"), [])
    }

    func testDateOrder() {
        assertFinds("01101234670417241726010111260201", .dateOrder, identifier: "17", severity: .warning)
        assertFinds("01101234670417241526010111260201", .dateOrder, identifier: "15", severity: .warning)
        XCTAssertEqual(kinds("01101234670417241726020111260201"), [])
    }

    func testWarningsDoNotFailValidation() {
        let barcode = GS1Barcode(raw: "01101234670417241726010111260201")
        XCTAssertEqual(barcode.issues.map{ $0.kind }, [.dateOrder])
        XCTAssertNoThrow(try barcode.validate())
    }

    // MARK: Valid barcodes

    func testValidBarcodesHaveNoIssues() {
        for raw in ["01101234670417243002\u{1D}1721103110S123456",
                    "0034012345000000000002101234670417243712",
                    "01912345678901213103001250"] {
            XCTAssertEqual(issues(raw), [], raw)
        }
    }

    // MARK: Robustness

    func testCustomApplicationIdentifier() {
        let barcode = GS1Barcode(raw: "90abc", customApplicationIdentifiers: [
            "custom": GS1ApplicationIdentifier("90", length: 2, type: .Numeric)
        ])
        XCTAssertEqual(barcode.elements.first, GS1Element(identifier: "90", value: "ab", endsWithSeparator: false))
        XCTAssertEqual(barcode.issues.map{ $0.kind }, [.unknownIdentifier(rest: "c")])
    }

    func testTruncatedDataDoesNotCrash() {
        for ai in GS1Barcode().applicationIdentifiers.values {
            let raw = ai.identifier + "2EUR123\u{1D}10LOT"
            for length in 0...raw.count {
                _ = GS1Barcode(raw: String(raw.prefix(length))).issues
            }
        }
    }
}

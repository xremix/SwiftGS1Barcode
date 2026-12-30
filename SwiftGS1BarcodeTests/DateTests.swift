//
//  DateTests.swift
//  SwiftGS1Barcode
//
//  Created by Toni Hoffmann on 26.06.17.
//  Copyright © 2017 Toni Hoffmann. All rights reserved.
//

import XCTest
@testable import SwiftGS1Barcode

class DateTests: XCTestCase {
    
    override func setUp() {
        super.setUp()
    }
    
    override func tearDown() {
        super.tearDown()
    }

    // Date Tests
    func testFrom() {
        let date = Date.from(year: 2017, month: 12, day: 24)
        
        XCTAssert(NSCalendar.current.component(.year, from: date as Date) == 2017)
        XCTAssert(NSCalendar.current.component(.month, from: date as Date) == 12)
        XCTAssert(NSCalendar.current.component(.day, from: date as Date) == 24)
    }
    
    /** GS1 uses the day 00 for the last day of the month */
    func testDayZeroIsLastDayOfMonth() {
        let expected = [
            "17251100": (2025, 11, 30),
            "17251200": (2025, 12, 31),
            "17250200": (2025, 2, 28),
            "17240200": (2024, 2, 29)
        ]
        for (raw, date) in expected {
            XCTAssertEqual(GS1Barcode(raw: raw).expirationDate, Date.from(year: date.0, month: date.1, day: date.2), raw)
        }
    }
    
    func testDateIsGregorian() {
        let components = Calendar(identifier: .gregorian).dateComponents([.year, .month, .day], from: GS1Barcode(raw: "17251130").expirationDate!)
        XCTAssertEqual(components.year, 2025)
        XCTAssertEqual(components.month, 11)
        XCTAssertEqual(components.day, 30)
    }
    
    func testCentury() {
        XCTAssertEqual(Date.fullYear(fromTwoDigits: 99, currentYear: 2026), 1999)
        XCTAssertEqual(Date.fullYear(fromTwoDigits: 77, currentYear: 2026), 1977)
        XCTAssertEqual(Date.fullYear(fromTwoDigits: 76, currentYear: 2026), 2076)
        XCTAssertEqual(Date.fullYear(fromTwoDigits: 26, currentYear: 2026), 2026)
        XCTAssertEqual(Date.fullYear(fromTwoDigits: 0, currentYear: 2026), 2000)
        XCTAssertEqual(Date.fullYear(fromTwoDigits: 10, currentYear: 2060), 2110)
        XCTAssertEqual(Date.fullYear(fromTwoDigits: 11, currentYear: 2060), 2011)
        XCTAssertEqual(GS1Barcode(raw: "11991231").productionDate, Date.from(year: 1999, month: 12, day: 31))
    }
}

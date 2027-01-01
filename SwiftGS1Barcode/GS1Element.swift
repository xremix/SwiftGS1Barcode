//
//  GS1Element.swift
//  SwiftGS1Barcode
//
//  Copyright © 2027 Toni Hoffmann. All rights reserved.
//

import Foundation

/** A single application identifier with its value, as it appears in the barcode */
public struct GS1Element: Equatable {
    /** The identifier as used by GS1ApplicationIdentifier, e.g. "310" for 3100 to 3109 */
    public let identifier: String
    /** The value as it appears in the barcode, including the decimal places indicator and currency code */
    public let value: String
    /** Whether a separator (ASCII 29) follows the value */
    public let endsWithSeparator: Bool
}

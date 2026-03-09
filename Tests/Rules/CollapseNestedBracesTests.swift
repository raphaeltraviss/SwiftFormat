//
//  CollapseNestedBracesTests.swift
//  SwiftFormatTests
//
//  Created by Raphael on 3/9/26.
//  Copyright © 2026 Nick Lockwood. All rights reserved.
//

import XCTest
@testable import SwiftFormat

final class CollapseNestedBracesTests: XCTestCase {
    func testCollapseNestedBracesInKnRStyle() {
        let input = """
        func foo() {
            if true {
                if true {
                    print("x")
                }
                   }
              }
        """
        let output = """
        func foo() {
            if true {
                if true {
                    print("x")
        }}}
        """
        testFormatting(for: input, output, rule: .collapseNestedBraces)
    }

    func testCollapseNestedBracesWithAllmanOpenBraceStyle() {
        let input = """
        func foo()
        {
            if true
            {
                if true
                {
                    print("x")
                  }
                }
        }
        """
        let output = """
        func foo()
        {
            if true
            {
                if true
                {
                    print("x")
        }}}
        """
        let options = FormatOptions(allmanBraces: true)
        testFormatting(for: input, output, rule: .collapseNestedBraces, options: options)
    }

    func testDoesNotCollapseBracesSeparatedByComment() {
        let input = """
        func foo() {
            if true {
                print("x")
            }
            // keep this separator
        }
        """
        testFormatting(for: input, rule: .collapseNestedBraces)
    }

    func testDoesNotCollapseWhenDisabledByOption() {
        let input = """
        func foo() {
            if true {
                if true {
                    print("x")
                }
            }
        }
        """
        let options = FormatOptions(collapseNestedBraces: false)
        testFormatting(for: input, rule: .collapseNestedBraces, options: options)
    }
}

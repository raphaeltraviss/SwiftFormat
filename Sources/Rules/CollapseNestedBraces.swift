//
//  CollapseNestedBraces.swift
//  SwiftFormat
//
//  Created by Raphael on 3/9/26.
//  Copyright © 2026 Nick Lockwood. All rights reserved.
//

import Foundation

public extension FormatRule {
    static let collapseNestedBraces = FormatRule(
        help: "Collapse consecutive nested closing braces onto a single line.",
        orderAfter: [.braces, .indent, .wrapMultilineStatementBraces],
        options: ["collapse-nested-braces"],
        sharedOptions: ["allman"]
    ) { formatter in
        guard formatter.options.collapseNestedBraces else {
            return
        }

        formatter.forEach(.endOfScope("}")) { i, _ in
            guard let braceRun = formatter.collapsibleClosingBraceRun(endingAt: i),
                  let firstBrace = braceRun.first,
                  let lastBrace = braceRun.last
            else {
                return
            }

            let indent = formatter.startOfScope(at: lastBrace).map { formatter.currentIndentForLine(at: $0) } ??
                formatter.currentIndentForLine(at: lastBrace)
            var replacement = [Token]()
            if !indent.isEmpty {
                replacement.append(.space(indent))
            }
            replacement += Array(repeating: .endOfScope("}"), count: braceRun.count)

            formatter.replaceTokens(in: formatter.startOfLine(at: firstBrace) ... lastBrace, with: replacement)
        }
    } examples: {
        """
        ```diff
          func foo() {
              if bar {
                  if baz {
                      quux()
        -         }
        -     }
        - }
        + }}}
        ```
        """
    }
}

extension Formatter {
    func collapsibleClosingBraceRun(endingAt outerBrace: Int) -> [Int]? {
        guard token(at: outerBrace) == .endOfScope("}"),
              closingBraceIsFirstTokenOnLine(at: outerBrace)
        else {
            return nil
        }
        if let nextBrace = index(of: .nonSpaceOrCommentOrLinebreak, after: outerBrace),
           token(at: nextBrace) == .endOfScope("}"),
           tokens[outerBrace + 1 ..< nextBrace].allSatisfy({ $0.isSpace || $0.isLinebreak })
        {
            return nil
        }

        var braces = [outerBrace]
        var currentBrace = outerBrace

        while let previousBrace = index(of: .nonSpaceOrCommentOrLinebreak, before: currentBrace) {
            guard token(at: previousBrace) == .endOfScope("}"),
                  closingBraceIsFirstTokenOnLine(at: previousBrace),
                  tokens[previousBrace + 1 ..< currentBrace].allSatisfy({ $0.isSpace || $0.isLinebreak })
            else {
                break
            }
            braces.append(previousBrace)
            currentBrace = previousBrace
        }

        guard braces.count > 1 else {
            return nil
        }

        return braces.reversed()
    }

    func closingBraceIsFirstTokenOnLine(at index: Int) -> Bool {
        guard token(at: index) == .endOfScope("}") else {
            return false
        }
        return tokens[startOfLine(at: index) ..< index].allSatisfy(\.isSpace)
    }
}

import XCTest
import XCResultKit
@testable import DangerSwiftKantoku

final class DangerSwiftKantokuTests: XCTestCase {
    private struct StubIssueSummary: PostableIssueSummary {
        var issueMessage: String
        var documentLocation: DocumentLocation?
    }

    private func makeLocation(url: String) -> DocumentLocation {
        func string(_ value: String) -> AnyObject {
            ["_type": ["_name": "String"], "_value": value] as AnyObject
        }
        let json: [String: AnyObject] = [
            "url": string(url),
            "concreteTypeName": string("DocumentLocation")
        ]
        return DocumentLocation(json)!
    }

    func test_unrecognizedLocation_passedToCustomPredicateAndPostedAsNormalWarning() {
        var normalWarnings: [String] = []
        var inlineWarnings: [(String, String, Int)] = []

        let kantoku = Kantoku(
            workingDirectoryPath: "/Users/me/sample",
            modifiedFiles: [],
            createdFiles: [],
            markdownCommentExecutor: { _ in },
            inlineCommentExecutor: { _, _, _ in },
            normalCommentExecutor: { _ in },
            inlineWarningExecutor: { message, filePath, lineNumber in
                inlineWarnings.append((message, filePath, lineNumber))
            },
            normalWarningExecutor: { message in
                normalWarnings.append(message)
            },
            inlineFailureExecutor: { _, _, _ in },
            normalFailureExecutor: { _ in }
        )

        let unrecognizedURL = "file:///Users/me/sample/Foo:Bar.swift"
        let summaries = [
            StubIssueSummary(issueMessage: "warning with unrecognized location", documentLocation: makeLocation(url: unrecognizedURL)),
            StubIssueSummary(issueMessage: "warning without location", documentLocation: nil)
        ]

        var receivedFilePaths: [String] = []
        let filtered = kantoku.summaries(of: summaries, filteredBy: .custom(predicate: { filePath in
            receivedFilePaths.append(filePath)
            return true
        }))

        XCTAssertEqual(receivedFilePaths, [unrecognizedURL])
        XCTAssertEqual(filtered.map(\.issueMessage), ["warning with unrecognized location"])

        kantoku.post(filtered, as: .warning)
        XCTAssertEqual(normalWarnings, ["warning with unrecognized location"])
        XCTAssertTrue(inlineWarnings.isEmpty)
    }

    func test_unrecognizedLocation_excludedByModifiedAndCreatedFiles() {
        let kantoku = Kantoku(
            workingDirectoryPath: "/Users/me/sample",
            modifiedFiles: ["Main/App.swift"],
            createdFiles: [],
            markdownCommentExecutor: { _ in },
            inlineCommentExecutor: { _, _, _ in },
            normalCommentExecutor: { _ in },
            inlineWarningExecutor: { _, _, _ in },
            normalWarningExecutor: { _ in },
            inlineFailureExecutor: { _, _, _ in },
            normalFailureExecutor: { _ in }
        )

        let summaries = [
            StubIssueSummary(issueMessage: "unrecognized", documentLocation: makeLocation(url: "file:///Users/me/sample/Foo:Bar.swift")),
            StubIssueSummary(issueMessage: "modified", documentLocation: makeLocation(url: "file:///Users/me/sample/Main/App.swift"))
        ]

        let filtered = kantoku.summaries(of: summaries, filteredBy: .modifiedAndCreatedFiles)
        XCTAssertEqual(filtered.map(\.issueMessage), ["modified"])
    }
}

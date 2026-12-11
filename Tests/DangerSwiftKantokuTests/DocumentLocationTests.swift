//
//  DocumentLocationTests.swift
//  
//
//  Created by 史 翔新 on 2022/02/10.
//

import XCTest
import XCResultKit
@testable import DangerSwiftKantoku

final class DocumentLocationTests: XCTestCase {
    
    func test_relativePath() throws {
        
        let errorRecord = ActionsInvocationRecord.errorFile()!
        let fileThatProducedError = errorRecord.issues.errorSummaries[0].documentLocationInCreatingWorkspace!
        assert(fileThatProducedError.url == "file:///Users/me/Documents/YUMEMI/Projects/sample/Main/SceneDelegate.swift#CharacterRangeLen=0&EndingColumnNumber=26&EndingLineNumber=21&StartingColumnNumber=26&StartingLineNumber=21")
        
        let basePath = "/Users/me/Documents/YUMEMI/Projects/sample"
        let expectedRelativePath = "Main/SceneDelegate.swift"
        let expectedQueries = DocumentLocation.FileQueries(startingLineNumber: 21, startingColumnNumber: 26, endingLineNumber: 21, endingColumnNumber: 26, characterRangeLen: 0)
        let result = try XCTUnwrap(fileThatProducedError.relativePath(against: basePath))
        XCTAssertEqual(result.filePath, expectedRelativePath)
        XCTAssertEqual(result.queries, expectedQueries)
        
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
    
    func test_relativePath_withColonInQuery_assetsMember() throws {
        
        let location = makeLocation(url: "file:///Users/me/sample/Resources/Assets.xcassets#Timestamp=720452015.568603&XcodeLocation=%7B%22Member%22:%22.%5C/hoge%5C/fuga.imageset%22%7D")
        let result = try XCTUnwrap(location.relativePath(against: "/Users/me/sample"))
        
        XCTAssertEqual(result.filePath, "Resources/Assets.xcassets")
        XCTAssertEqual(result.queries, DocumentLocation.FileQueries())
        
    }
    
    func test_relativePath_withColonInQuery_xcodeproj() throws {
        
        let location = makeLocation(url: "/Users/me/sample/Example.xcodeproj#Timestamp=817955477.740054&XcodeLocation=%7B%22Selection%22:%7B%22Targets%22:%5B%22ExampleTarget%22%5D%7D%7D")
        let result = try XCTUnwrap(location.relativePath(against: "/Users/me/sample"))
        
        XCTAssertEqual(result.filePath, "Example.xcodeproj")
        XCTAssertEqual(result.queries, DocumentLocation.FileQueries())
        
    }
    
    func test_relativePath_withUnknownPathPattern_returnsNil() {
        
        let basePath = "/Users/me/sample"
        XCTAssertNil(makeLocation(url: "file:///Users/me/sample/Foo:Bar.swift").relativePath(against: basePath))
        XCTAssertNil(makeLocation(url: "file:///Users/me/sample//Foo.swift").relativePath(against: basePath))
        XCTAssertNil(makeLocation(url: "relative/Foo.swift").relativePath(against: basePath))
        
    }
    
    func test_relativePath_outsideOfRepository() {
        
        let url = "file:///Users/me/Library/Developer/Xcode/DerivedData/Foo.swift"
        let result = makeLocation(url: url).relativePath(against: "/Users/me/sample")
        
        XCTAssertEqual(result?.filePath, url)
        XCTAssertNil(result?.queries)
        
    }
    
}

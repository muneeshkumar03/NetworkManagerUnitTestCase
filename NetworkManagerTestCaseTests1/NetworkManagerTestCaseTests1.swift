//
//  NetworkManagerTestCaseTests1.swift
//  NetworkManagerTestCaseTests1
//
//  Created by Muneesh on 09/12/25.
//

import XCTest
@testable import NetworkManagerTestCase


final class NetworkManagerTestCaseTests1: XCTestCase {
    
    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.
    }
    
    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }
    
    // Test successful API call
    func testFetchUserSuccessful() {
        //  Create the mock session
        let mockSession = MockUrlSession()
        //  Set up what the mock should return
        let jsonString = """
                [
                    {"id": 1, "name": "John Doe", "email": "john@example.com"},
                    {"id": 2, "name": "Jane Smith", "email": "jane@example.com"}
                ]
                """
        let mockData = jsonString.data(using: .utf8)!
        
        let mockResponse = HTTPURLResponse(url: URL(string: "https://api.example.com/users")!, statusCode: 200, httpVersion: nil, headerFields: ["Content-Type": "application/json"])!
        
        mockSession.mockData = mockData
        mockSession.mockResponse = mockResponse
        mockSession.mockError = nil
        
        //  Create NetworkManager with the MOCK session
        let networkManager = NetworkManager(session: mockSession)
        //  Set up expectation (for async testing)
        let expectation = XCTestExpectation(description: "Fetch users")
        //  Call the method being tested
        
        networkManager.fetchUsers { (result: Result<[User], any Error>) in
            switch result {
            case .success(let users):
                //  Verify the results
                XCTAssertEqual(users.count, 2)
                XCTAssertEqual(users[0].name, "John Doe")
                XCTAssertEqual(users[1].name, "Jane Smith")
                expectation.fulfill()
            case .failure(let error):
                XCTFail("Expected success but got error: \(error)")
                
            }
        }
        //  Wait for async completion
        wait(for: [expectation], timeout: 1.0)
    }
    
    // Test network error
    func testFetchUsersNetworkError() {
        let mockSession = MockUrlSession()
        
        // Set up the mock to return an error
        mockSession.mockError = URLError(.notConnectedToInternet)
        
        let networkManager = NetworkManager(session: mockSession)
        let expectation = XCTestExpectation(description: "Network error")
        
        networkManager.fetchUsers { (result: Result<[User], any Error>) in
            switch result {
            case .success:
                XCTFail("Expected error but got success")
                
            case .failure(let error):
                // Verify we got the right error
                XCTAssertTrue(error is URLError)
                let urlError = error as! URLError
                XCTAssertEqual(urlError.code, .notConnectedToInternet)
                expectation.fulfill()
            }
        }
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    // Test invalid JSON response
    func testFetchUsersInvalidJSON() {
        let mockSession = MockUrlSession()
        
        // Return invalid JSON
        mockSession.mockData = "Invalid JSON".data(using: .utf8)
        mockSession.mockResponse = HTTPURLResponse(
            url: URL(string: "https://api.example.com")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )
        
        let networkManager = NetworkManager(session: mockSession)
        let expectation = XCTestExpectation(description: "Invalid JSON")
        
        networkManager.fetchUsers { (result: Result<[User], any Error>) in
            switch result {
            case .success:
                XCTFail("Expected parsing error")
                
            case .failure(let error):
                // Verify we got a decoding error
                XCTAssertTrue(error is DecodingError)
                expectation.fulfill()
            }
        }
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    func testPerformanceExample() throws {
        // This is an example of a performance test case.
        measure {
            // Put the code you want to measure the time of here.
        }
    }
    
}

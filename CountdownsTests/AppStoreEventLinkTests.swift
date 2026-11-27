import Foundation
import Testing
@testable import Countdowns

struct AppStoreEventLinkTests {

    @Test func `Bare link falls back to a generic intro`() throws {
        let url = try #require(URL(string: "https://www.256arts.com/countdowns/appstoreevent"))
        let link = try #require(AppStoreEventLink.parse(url))
        #expect(link.title == nil)
        #expect(link.destination == nil)
    }

    @Test func `Title and destination are parsed and decoded`() throws {
        let url = try #require(URL(string: "https://www.256arts.com/countdowns/appstoreevent?title=New%20Movie%21&destination=addMovieEvent"))
        let link = try #require(AppStoreEventLink.parse(url))
        #expect(link.title == "New Movie!")
        #expect(link.destination == .addMovieEvent)
    }

    @Test func `Unknown destination is dropped, not treated as an error`() throws {
        let url = try #require(URL(string: "https://www.256arts.com/countdowns/appstoreevent?destination=deleteEverything"))
        let link = try #require(AppStoreEventLink.parse(url))
        #expect(link.destination == nil)
    }

    @Test func `Duplicate query items use the first occurrence`() throws {
        let url = try #require(URL(string: "https://www.256arts.com/countdowns/appstoreevent?title=First&title=Second&destination=importCalendar&destination=addCommonEvent"))
        let link = try #require(AppStoreEventLink.parse(url))
        #expect(link.title == "First")
        #expect(link.destination == .importCalendar)
    }

    @Test(arguments: [
        "https://www.256arts.com/countdowns/appstoreevent/",
        "https://www.256arts.com/countdowns/appstoreevent/extra",
        "https://www.256arts.com/countdowns/otherevent",
        "https://evil.example.com/countdowns/appstoreevent",
        "http://www.256arts.com/countdowns/appstoreevent",
        "countdowns://appstoreevent",
        "https://www.256arts.com/joincommunity/",
    ])
    func `Unrelated or spoofed URLs are not handled`(urlString: String) throws {
        let url = try #require(URL(string: urlString))
        #expect(AppStoreEventLink.parse(url) == nil)
    }

}

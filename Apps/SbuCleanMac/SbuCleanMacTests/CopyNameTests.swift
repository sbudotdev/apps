import Testing
@testable import SbuClean

struct CopyNameTests {
    @Test(arguments: [
        "IMG_0001 (1).jpg", "IMG_0001(2).HEIC", "vacanza copia.jpg", "vacanza copia 3.png", "holiday copy.jpg",
        "holiday copy 2.jpg", "scan-copy.tiff", "foto_Copia.jpg", "IMG_0001 (12)",
    ])
    func copies(name: String) {
        #expect(CopyName.looksLikeCopy(name))
    }

    @Test(arguments: [
        "IMG_0001.jpg", "copia di sicurezza.jpg", "photocopy.jpg", "(1) primo.jpg", "IMG (1) finale.jpg", "2024 (estate).jpg", "copy.jpg", ".jpg",
    ])
    func originals(name: String) {
        #expect(!CopyName.looksLikeCopy(name))
    }
}

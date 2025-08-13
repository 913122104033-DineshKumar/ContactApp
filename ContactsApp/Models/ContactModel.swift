import UIKit

class Contact
{
    private(set) var name: String
    private(set) var number: String
    
    init(contactName name: String, contactNumber number: String)
    {
        self.name = name
        self.number = number
    }
    
    public func setName(name: String)
    {
        self.name = name
    }
    
    public func setNumber(number: String)
    {
        self.number = number
    }
    
    public func toString() -> String
    {
         return """
            \(self.name)
            \(self.number)
        """
    }
    
}

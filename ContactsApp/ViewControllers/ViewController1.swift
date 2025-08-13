import UIKit

class ViewController1: UIViewController, UITableViewDelegate
{
    private var contactList: [Contact] = []
    private var filteredContactList: [Contact] = []
    
    private var isSearching: Bool = false
    
    private lazy var indexToUpdate: Int? = nil
    
    private lazy var contactSearchController: UISearchController = UISearchController()
    
    private let contacTableView: UITableView =
    {
        let contacTableView = UITableView()
        
        contacTableView.register(
            CustomTableCell.self,
            forCellReuseIdentifier: "CustomTableCell"
        )
        contacTableView.translatesAutoresizingMaskIntoConstraints = false
        contacTableView.estimatedRowHeight = 300
        contacTableView.rowHeight = 70
        
        return contacTableView
    }()
    
    override func viewDidLoad()
    {
        super.viewDidLoad()
        
        self.setUIs()
    }
    
}

extension ViewController1
{
    private func setUIs()
    {
        self.title = "Contacts"
        let configurations = UIImage.SymbolConfiguration(pointSize: 22, weight: .bold, scale: .large)
        self.navigationController?.navigationBar.prefersLargeTitles = true
        self.navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "person.fill.badge.plus", withConfiguration: configurations),
            style: .done,
            target: self,
            action: #selector(self.addButtonTapAction)
        )
        
        self.view.backgroundColor = .white
        
        self.view.addSubview(self.contacTableView)
        self.contacTableView.delegate = self
        self.contacTableView.dataSource = self
        
        self.configureSearchController()
        
        self.setConstraints()
    }
    
    private func setConstraints()
    {
        NSLayoutConstraint.activate([
            self.contacTableView.topAnchor.constraint(equalTo: self.view.topAnchor, constant: 20),
            self.contacTableView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            self.contacTableView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            self.contacTableView.bottomAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.bottomAnchor),
            
        ])
    }
    
    @objc private func addButtonTapAction()
    {
        let viewController2 = ViewController2(nil)
        viewController2.delegate = self
        self.navigationController?.pushViewController(viewController2, animated: true)
    }
    
    private func updateContactData(at index: Int, contactToUpdate: Contact)
    {
        if self.isSearching
        {
            let previousContact = self.filteredContactList[index]
            
            self.filteredContactList[index] = contactToUpdate
            
            if let actualIndex = self.contactList.firstIndex(where: { $0 === previousContact })
            {
                self.contactList[actualIndex] = contactToUpdate
            }
        } else
        {
            self.contactList[index] = contactToUpdate
        }
        
        self.contacTableView.reloadData()
    }
    
    @objc private func onDelete(_ sender: UIButton)
    {
        let index = sender.tag
        
        if self.isSearching
        {
            let contactToDelete = self.filteredContactList[index]
            
            if let actualIndex = self.contactList.firstIndex(where: { $0 === contactToDelete })
            {
                self.contactList.remove(at: actualIndex)
            }
            self.filteredContactList.remove(at: index)
        } else
        {
            self.contactList.remove(at: index)
        }

        self.contacTableView.reloadData()
    }
    
    private func handleNavigation(contact: Contact)
    {
        let viewController2 = ViewController2(contact)
        viewController2.delegate = self
        self.navigationController?.pushViewController(viewController2, animated: true)
    }
}

extension ViewController1: UITableViewDataSource
{
    func tableView(_ contacTableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = CustomTableCell()
        
        if self.isSearching
        {
            cell.configure(self.filteredContactList[indexPath.row])
            
        } else
        {
            cell.configure(self.contactList[indexPath.row])
            
        }
        cell.deleteButton?.tag = indexPath.row
        cell.deleteButton?.addTarget(self, action: #selector(onDelete(_:)), for: .touchUpInside)
        
        return cell
    }

    
    func tableView(_ contacTableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        
        if isSearching
        {
            return self.filteredContactList.count
        }
        
        return self.contactList.count
    }
    
    func tableView(_ contacTableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        if self.isSearching
        {
            self.handleNavigation(contact: self.filteredContactList[indexPath.row])
        } else
        {
            self.handleNavigation(contact: self.contactList[indexPath.row])
        }
        
        self.indexToUpdate = indexPath.row
        
        self.contacTableView.deselectRow(at: indexPath, animated: true)
    }
    
}

extension ViewController1: DataDelegate
{
    func receiveContact(_ contact: Contact, isCreated: Bool)
    {
        if isCreated
        {
            self.contactList.append(contact)
            self.contacTableView.reloadData()
        } else
        {
            if let index = self.indexToUpdate
            {
                self.updateContactData(at: index, contactToUpdate: contact)
            }
        }
    }
}

extension ViewController1: UISearchBarDelegate, UISearchResultsUpdating
{
    func updateSearchResults(for searchController: UISearchController)
    {
        let searchQuery = searchController.searchBar.text
        
        guard let searchText = searchQuery else { return }
        
        if searchText.isEmpty
        {
            self.isSearching = false
        } else
        {
            self.isSearching = true
        }
        
        self.filteredContactList.removeAll()
        
        for index in 0..<self.contactList.count
        {
            if self.contactList[index].name.lowercased().starts(with: searchText.lowercased()) || self.contactList[index].number.starts(with: searchText)
            {
                self.filteredContactList.append(self.contactList[index])
            }
        }
        
        self.contacTableView.reloadData()
        
    }
    
    func searchBarShouldBeginEditing(_ searchBar: UISearchBar) -> Bool
    {
        
        guard let searchQuery = searchBar.text else { return false }
        
        if searchQuery.isEmpty
        {
            self.isSearching = false
        } else
        {
            self.isSearching = true
        }
        
        return true
    }
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar)
    {
        self.isSearching = false
        self.filteredContactList.removeAll()
        self.contacTableView.reloadData()
    }
    
    private func configureSearchController()
    {
        self.contactSearchController = UISearchController(searchResultsController: nil)
        self.contactSearchController.searchResultsUpdater = self
        self.contactSearchController.searchBar.delegate = self
        self.contactSearchController.searchBar.placeholder = "Search"
        self.contactSearchController.searchBar.sizeToFit()
        
        self.contacTableView.tableHeaderView = self.contactSearchController.searchBar
    }
    
}

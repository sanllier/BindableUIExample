import UIKit
import Combine

final class UIKitCharacterDetailViewController: CommonCombineBindableViewController<
    CharacterDetailScreenViewState,
    CharacterDetailScreenAction
> {
    private lazy var characterImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.backgroundColor = .systemGray5
        imageView.layer.cornerRadius = 60
        return imageView
    }()
    
    private lazy var imageActivityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.hidesWhenStopped = true
        return indicator
    }()
    
    private lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .insetGrouped)
        tableView.delegate = self
        tableView.dataSource = self
        tableView.allowsSelection = false
        tableView.isScrollEnabled = false
        tableView.register(CharacterDetailCell.self, forCellReuseIdentifier: CharacterDetailCell.reuseIdentifier)
        return tableView
    }()
    
    private lazy var activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.hidesWhenStopped = true
        return indicator
    }()
    
    private lazy var errorLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.numberOfLines = 0
        label.textColor = .systemRed
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.isHidden = true
        return label
    }()
    
    private lazy var retryButton: UIButton = {
        var config = UIButton.Configuration.borderedProminent()
        config.title = "Попробовать снова"
        let button = UIButton(configuration: config)
        button.isHidden = true
        button.addTarget(self, action: #selector(retryButtonTapped), for: .touchUpInside)
        return button
    }()
    
    private var characterData: [CharacterDetailItem] = []

    override func setupViews() {
        super.setupViews()
        view.backgroundColor = .systemGroupedBackground
        title = "Информация о персонаже"
        
        [characterImageView, imageActivityIndicator, tableView, activityIndicator, errorLabel, retryButton].forEach {
            view.addSubview($0)
        }
    }

    override func setupConstraints() {
        super.setupConstraints()
        
        [characterImageView, imageActivityIndicator, tableView, activityIndicator, errorLabel, retryButton].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        
        NSLayoutConstraint.activate([
            characterImageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            characterImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            characterImageView.widthAnchor.constraint(equalToConstant: 120),
            characterImageView.heightAnchor.constraint(equalToConstant: 120),
            
            imageActivityIndicator.centerXAnchor.constraint(equalTo: characterImageView.centerXAnchor),
            imageActivityIndicator.centerYAnchor.constraint(equalTo: characterImageView.centerYAnchor),
            
            tableView.topAnchor.constraint(equalTo: characterImageView.bottomAnchor, constant: 20),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            errorLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            errorLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -30),
            errorLabel.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 20),
            errorLabel.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -20),
            
            retryButton.topAnchor.constraint(equalTo: errorLabel.bottomAnchor, constant: 20),
            retryButton.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    override func viewDidApplyViewState(_ viewState: CharacterDetailScreenViewState) {
        super.viewDidApplyViewState(viewState)
        if case .loading = viewState.loadingState {
            if characterData.isEmpty {
                if let characterDriver = driver as? CharacterDetailScreenDriver {
                    characterDriver.startLoadingCharacter()
                }
            }
        }
        
        switch viewState.loadingState {
        case .loading:
            showLoading()
        case .loaded(let character):
            showCharacter(character)
        case .failure(let error):
            showError(error)
        }
    }
    
    private func showLoading() {
        characterImageView.isHidden = true
        tableView.isHidden = true
        errorLabel.isHidden = true
        retryButton.isHidden = true
        activityIndicator.startAnimating()
    }
    
    private func showCharacter(_ character: Character) {
        activityIndicator.stopAnimating()
        errorLabel.isHidden = true
        retryButton.isHidden = true
        characterImageView.isHidden = false
        tableView.isHidden = false
        
        title = character.name
        loadCharacterImage(from: character.image)
        characterData = buildCharacterDetailItems(from: character)
        tableView.reloadData()
    }
    
    private func showError(_ error: String) {
        activityIndicator.stopAnimating()
        characterImageView.isHidden = true
        tableView.isHidden = true
        errorLabel.isHidden = false
        retryButton.isHidden = false
        errorLabel.text = "Ошибка загрузки:\n\(error)"
    }
    
    private func loadCharacterImage(from urlString: String) {
        guard let url = URL(string: urlString) else { return }
        
        imageActivityIndicator.startAnimating()
        characterImageView.image = nil
        
        URLSession.shared.dataTask(with: url) { [weak self] data, _, error in
            DispatchQueue.main.async {
                self?.imageActivityIndicator.stopAnimating()
                
                if let data = data, let image = UIImage(data: data) {
                    self?.characterImageView.image = image
                }
            }
        }.resume()
    }
    
    private func buildCharacterDetailItems(from character: Character) -> [CharacterDetailItem] {
        var items: [CharacterDetailItem] = []
        
        items.append(.info(title: "ID", value: "\(character.id)"))
        items.append(.info(title: "Имя", value: character.name))
        items.append(.info(title: "Статус", value: character.status.rawValue))
        items.append(.info(title: "Вид", value: character.species))
        
        if !character.type.isEmpty {
            items.append(.info(title: "Тип", value: character.type))
        }
        
        items.append(.info(title: "Пол", value: character.gender.rawValue))
        items.append(.info(title: "Происхождение", value: character.origin.name))
        items.append(.info(title: "Текущая локация", value: character.location.name))
        items.append(.info(title: "Количество эпизодов", value: "\(character.episode.count)"))

        if let createdDate = character.createdDate {
            let formatter = DateFormatter()
            formatter.dateStyle = .long
            formatter.timeStyle = .short
            formatter.locale = Locale(identifier: "ru_RU")
            items.append(.info(title: "Создан", value: formatter.string(from: createdDate)))
        }
        
        return items
    }
    
    @objc private func retryButtonTapped() {
        send(.loadCharacter(id: (driver as? CharacterDetailScreenDriver)?.viewState().characterId ?? 0))
    }
}

// MARK: - UITableViewDataSource

extension UIKitCharacterDetailViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return characterData.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let item = characterData[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: CharacterDetailCell.reuseIdentifier, for: indexPath) as! CharacterDetailCell
        
        switch item {
        case .info(let title, let value):
            cell.configure(title: title, value: value)
        }
        
        return cell
    }
}

// MARK: - UITableViewDelegate

extension UIKitCharacterDetailViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
}

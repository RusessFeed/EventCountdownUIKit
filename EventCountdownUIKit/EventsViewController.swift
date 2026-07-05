import UIKit

final class EventsViewController: UITableViewController {
    private let store: EventStore
    private var refreshTimer: Timer?

    init(store: EventStore) {
        self.store = store
        super.init(style: .insetGrouped)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "События"
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            systemItem: .add,
            primaryAction: UIAction { [weak self] _ in self?.showAddEvent() }
        )
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "EventCell")
        refreshEmptyState()
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) {
            [weak self] _ in self?.tableView.reloadData()
        }
    }

    deinit {
        refreshTimer?.invalidate()
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        store.events.count
    }

    override func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {
        let event = store.events[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: "EventCell", for: indexPath)
        var content = cell.defaultContentConfiguration()
        content.text = event.title
        content.secondaryText = event.date.formatted(date: .abbreviated, time: .shortened)
        content.image = UIImage(systemName: "calendar.badge.clock")
        content.imageProperties.tintColor = .systemIndigo
        cell.contentConfiguration = content

        let label = UILabel()
        label.text = event.countdownText()
        label.font = .preferredFont(forTextStyle: .caption1)
        label.textColor = .secondaryLabel
        cell.accessoryView = label
        return cell
    }

    override func tableView(
        _ tableView: UITableView,
        commit editingStyle: UITableViewCell.EditingStyle,
        forRowAt indexPath: IndexPath
    ) {
        guard editingStyle == .delete else { return }
        store.delete(at: indexPath.row)
        tableView.deleteRows(at: [indexPath], with: .automatic)
        refreshEmptyState()
    }

    private func showAddEvent() {
        let form = AddEventViewController()
        form.onSave = { [weak self] title, date in
            self?.store.add(title: title, date: date)
            self?.tableView.reloadData()
            self?.refreshEmptyState()
        }
        present(UINavigationController(rootViewController: form), animated: true)
    }

    private func refreshEmptyState() {
        guard store.events.isEmpty else {
            tableView.backgroundView = nil
            return
        }
        let label = UILabel()
        label.text = "Добавьте событие,\nкоторого ждёте"
        label.numberOfLines = 0
        label.textAlignment = .center
        label.textColor = .secondaryLabel
        tableView.backgroundView = label
    }
}

private final class AddEventViewController: UIViewController {
    var onSave: ((String, Date) -> Void)?
    private let titleField = UITextField()
    private let datePicker = UIDatePicker()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Новое событие"
        view.backgroundColor = .systemGroupedBackground
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            systemItem: .cancel,
            primaryAction: UIAction { [weak self] _ in self?.dismiss(animated: true) }
        )
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            systemItem: .save,
            primaryAction: UIAction { [weak self] _ in self?.save() }
        )

        titleField.placeholder = "Название события"
        titleField.borderStyle = .roundedRect
        datePicker.datePickerMode = .dateAndTime
        datePicker.minimumDate = .now
        datePicker.preferredDatePickerStyle = .inline

        let stack = UIStackView(arrangedSubviews: [titleField, datePicker])
        stack.axis = .vertical
        stack.spacing = 20
        view.addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20)
        ])
    }

    private func save() {
        let title = titleField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !title.isEmpty else { return }
        onSave?(title, datePicker.date)
        dismiss(animated: true)
    }
}

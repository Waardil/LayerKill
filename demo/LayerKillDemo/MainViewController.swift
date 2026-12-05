// LayerKill test harness.
// Every row below presents a different kind of popup / overlay so you can
// practice targeting it with LayerKill's two-finger long-press.

import UIKit
import WebKit

// MARK: - Demo catalogue

enum DemoKind: Int, CaseIterable {
    // Section 0 — UIAlertController
    case alertSimple, alertDestructive, alertActionSheet, alertWithField, alertManyActions
    // Section 1 — Custom modal popups
    case customCenteredCard, customBottomSheet, customTopBanner, customToast, customSideDrawer
    // Section 2 — Content views inside a popup
    case textViewPopup, scrollViewPopup, tableViewPopup, collectionViewPopup, stackViewPopup
    case visualEffectBlurPopup, webViewPopup, imageViewPopup, pickerPopup, datePickerPopup
    // Section 3 — Overlays
    case activitySpinner, progressBar, blockingLoader, dropShadowCard, screenMirroring
    // Section 4 — RASP / security-style popups (test scenarios)
    case raspJailbreakAlert, raspScreenRecordAlert, raspDebuggerAlert, raspSessionExpired, raspTransactionBlocked
    // Section 5 — Container controllers
    case fullScreenModal, navigationStackModal, tabBarModal, pageSheetModal

    var title: String {
        switch self {
        case .alertSimple:            return "UIAlertController · simple"
        case .alertDestructive:       return "UIAlertController · destructive"
        case .alertActionSheet:       return "UIAlertController · action sheet"
        case .alertWithField:         return "UIAlertController · with text field"
        case .alertManyActions:       return "UIAlertController · many actions"

        case .customCenteredCard:     return "Custom centered card"
        case .customBottomSheet:      return "Custom bottom sheet"
        case .customTopBanner:        return "Top banner"
        case .customToast:            return "Bottom toast"
        case .customSideDrawer:       return "Side drawer"

        case .textViewPopup:          return "UITextView popup"
        case .scrollViewPopup:        return "UIScrollView popup"
        case .tableViewPopup:         return "UITableView popup"
        case .collectionViewPopup:    return "UICollectionView popup"
        case .stackViewPopup:         return "UIStackView popup"
        case .visualEffectBlurPopup:  return "UIVisualEffectView blur popup"
        case .webViewPopup:           return "WKWebView popup"
        case .imageViewPopup:         return "UIImageView popup"
        case .pickerPopup:            return "UIPickerView popup"
        case .datePickerPopup:        return "UIDatePicker popup"

        case .activitySpinner:        return "Activity spinner overlay"
        case .progressBar:            return "UIProgressView popup"
        case .blockingLoader:         return "Blocking loader (full screen)"
        case .dropShadowCard:         return "Drop-shadow card"
        case .screenMirroring:        return "Screen mirroring warning"

        case .raspJailbreakAlert:     return "RASP · jailbreak detected"
        case .raspScreenRecordAlert:  return "RASP · screen recording"
        case .raspDebuggerAlert:      return "RASP · debugger attached"
        case .raspSessionExpired:     return "RASP · session expired"
        case .raspTransactionBlocked: return "RASP · transaction blocked"

        case .fullScreenModal:        return "Full-screen modal VC"
        case .navigationStackModal:   return "Navigation stack modal"
        case .tabBarModal:            return "Tab bar modal"
        case .pageSheetModal:         return "Page-sheet modal"
        }
    }
}

enum DemoSection: Int, CaseIterable {
    case alerts, customPopups, contentPopups, overlays, rasp, containers

    var title: String {
        switch self {
        case .alerts:        return "UIAlertController variants"
        case .customPopups:  return "Custom popups / sheets"
        case .contentPopups: return "Content views in a popup"
        case .overlays:      return "Overlays & loaders"
        case .rasp:          return "RASP / security popups"
        case .containers:    return "Container-controller modals"
        }
    }

    var rows: [DemoKind] {
        switch self {
        case .alerts:        return [.alertSimple, .alertDestructive, .alertActionSheet, .alertWithField, .alertManyActions]
        case .customPopups:  return [.customCenteredCard, .customBottomSheet, .customTopBanner, .customToast, .customSideDrawer]
        case .contentPopups: return [.textViewPopup, .scrollViewPopup, .tableViewPopup, .collectionViewPopup, .stackViewPopup,
                                     .visualEffectBlurPopup, .webViewPopup, .imageViewPopup, .pickerPopup, .datePickerPopup]
        case .overlays:      return [.activitySpinner, .progressBar, .blockingLoader, .dropShadowCard, .screenMirroring]
        case .rasp:          return [.raspJailbreakAlert, .raspScreenRecordAlert, .raspDebuggerAlert,
                                     .raspSessionExpired, .raspTransactionBlocked]
        case .containers:    return [.fullScreenModal, .navigationStackModal, .tabBarModal, .pageSheetModal]
        }
    }
}

// MARK: - Main table

final class MainViewController: UITableViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "LayerKill Demo"
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "c")

        let hero = HeroHeaderView(frame: CGRect(x: 0, y: 0, width: view.bounds.width, height: 140))
        tableView.tableHeaderView = hero

        if #available(iOS 13.0, *) {
            navigationItem.rightBarButtonItem = UIBarButtonItem(
                image: UIImage(systemName: "info.circle"),
                style: .plain, target: self, action: #selector(showInfo))
        }
    }

    @objc private func showInfo() {
        let msg = """
        Tap any row to present that popup / overlay.

        LayerKill gestures (while this app is in the allowlist):
         • Two-finger long-press — layer action sheet (Remove / Send to Last / Hide / Close App / Hierarchy).
         • Two-finger triple tap — full ancestor hierarchy browser.
         • Three-finger single tap — undo last action.
        """
        let ac = UIAlertController(title: "Gestures", message: msg, preferredStyle: .alert)
        ac.addAction(UIAlertAction(title: "OK", style: .default))
        present(ac, animated: true)
    }

    // MARK: Data source

    override func numberOfSections(in tableView: UITableView) -> Int { DemoSection.allCases.count }
    override func tableView(_ t: UITableView, numberOfRowsInSection s: Int) -> Int {
        DemoSection(rawValue: s)?.rows.count ?? 0
    }
    override func tableView(_ t: UITableView, titleForHeaderInSection s: Int) -> String? {
        DemoSection(rawValue: s)?.title
    }
    override func tableView(_ t: UITableView, cellForRowAt ip: IndexPath) -> UITableViewCell {
        let cell = t.dequeueReusableCell(withIdentifier: "c", for: ip)
        let kind = DemoSection(rawValue: ip.section)!.rows[ip.row]
        cell.textLabel?.text = kind.title
        cell.accessoryType   = .disclosureIndicator
        return cell
    }

    // MARK: Routing

    override func tableView(_ t: UITableView, didSelectRowAt ip: IndexPath) {
        t.deselectRow(at: ip, animated: true)
        let kind = DemoSection(rawValue: ip.section)!.rows[ip.row]
        switch kind {
        case .alertSimple:            showSimpleAlert()
        case .alertDestructive:       showDestructiveAlert()
        case .alertActionSheet:       showActionSheet(from: t.cellForRow(at: ip))
        case .alertWithField:         showAlertWithTextField()
        case .alertManyActions:       showAlertManyActions()

        case .customCenteredCard:     showCustomCenteredCard()
        case .customBottomSheet:      showCustomBottomSheet()
        case .customTopBanner:        showTopBanner()
        case .customToast:            showToast("Looks good. The toast lives at the bottom.")
        case .customSideDrawer:       showSideDrawer()

        case .textViewPopup:          showTextViewPopup()
        case .scrollViewPopup:        showScrollViewPopup()
        case .tableViewPopup:         showTableViewPopup()
        case .collectionViewPopup:    showCollectionViewPopup()
        case .stackViewPopup:         showStackViewPopup()
        case .visualEffectBlurPopup:  showBlurPopup()
        case .webViewPopup:           showWebViewPopup()
        case .imageViewPopup:         showImageViewPopup()
        case .pickerPopup:            showPickerViewPopup()
        case .datePickerPopup:        showDatePickerPopup()

        case .activitySpinner:        showActivitySpinner()
        case .progressBar:            showProgressBar()
        case .blockingLoader:         showBlockingLoader()
        case .dropShadowCard:         showDropShadowCard()
        case .screenMirroring:        showScreenMirroringWarning()

        case .raspJailbreakAlert:     showRASPAlert(.jailbreak)
        case .raspScreenRecordAlert:  showRASPAlert(.screenRecord)
        case .raspDebuggerAlert:      showRASPAlert(.debugger)
        case .raspSessionExpired:     showRASPAlert(.sessionExpired)
        case .raspTransactionBlocked: showRASPAlert(.transactionBlocked)

        case .fullScreenModal:        showFullScreenModal()
        case .navigationStackModal:   showNavigationStackModal()
        case .tabBarModal:            showTabBarModal()
        case .pageSheetModal:         showPageSheetModal()
        }
    }
}

// MARK: - Hero header

private final class HeroHeaderView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = UIColor(red: 0.043, green: 0.071, blue: 0.125, alpha: 1)

        let title = UILabel()
        title.text = "LayerKill  —  Test Harness"
        title.textColor = .white
        title.font = .systemFont(ofSize: 26, weight: .heavy)
        let sub = UILabel()
        sub.text = "Try every popup. Then two-finger long-press."
        sub.textColor = UIColor(white: 1, alpha: 0.72)
        sub.font = .systemFont(ofSize: 14, weight: .medium)

        let stack = UIStackView(arrangedSubviews: [title, sub])
        stack.axis = .vertical
        stack.spacing = 6
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }
    required init?(coder: NSCoder) { fatalError() }
}

// MARK: - UIAlertController variants

private extension MainViewController {

    func showSimpleAlert() {
        let ac = UIAlertController(title: "Hello",
                                   message: "A plain UIAlertController alert.",
                                   preferredStyle: .alert)
        ac.addAction(UIAlertAction(title: "OK", style: .default))
        present(ac, animated: true)
    }

    func showDestructiveAlert() {
        let ac = UIAlertController(title: "Delete account?",
                                   message: "This cannot be undone.",
                                   preferredStyle: .alert)
        ac.addAction(UIAlertAction(title: "Delete", style: .destructive))
        ac.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(ac, animated: true)
    }

    func showActionSheet(from sourceView: UIView?) {
        let ac = UIAlertController(title: nil,
                                   message: "Pick an action",
                                   preferredStyle: .actionSheet)
        ["Share", "Copy link", "Report", "Block"].forEach { title in
            ac.addAction(UIAlertAction(title: title, style: .default))
        }
        ac.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        if let pop = ac.popoverPresentationController, let v = sourceView {
            pop.sourceView = v
            pop.sourceRect = v.bounds
        }
        present(ac, animated: true)
    }

    func showAlertWithTextField() {
        let ac = UIAlertController(title: "Enter code",
                                   message: "6-digit OTP sent to your device",
                                   preferredStyle: .alert)
        ac.addTextField { tf in
            tf.placeholder = "OTP"
            tf.keyboardType = .numberPad
        }
        ac.addAction(UIAlertAction(title: "Verify", style: .default))
        ac.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(ac, animated: true)
    }

    func showAlertManyActions() {
        let ac = UIAlertController(title: "Export",
                                   message: "Choose a format",
                                   preferredStyle: .alert)
        ["PDF", "PNG", "JPEG", "SVG", "HEIC", "TIFF", "Markdown"].forEach { title in
            ac.addAction(UIAlertAction(title: title, style: .default))
        }
        ac.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(ac, animated: true)
    }
}

// MARK: - Custom popups

private extension MainViewController {

    func showCustomCenteredCard() {
        let overlay = DimOverlay(frame: view.bounds)

        let card = UIView()
        card.backgroundColor = .systemBackground
        card.layer.cornerRadius = 18
        card.layer.shadowColor = UIColor.black.cgColor
        card.layer.shadowOpacity = 0.25
        card.layer.shadowRadius = 20
        card.layer.shadowOffset = CGSize(width: 0, height: 8)
        card.translatesAutoresizingMaskIntoConstraints = false

        let title = UILabel()
        title.text = "Custom centered card"
        title.font = .systemFont(ofSize: 20, weight: .bold)

        let body = UILabel()
        body.text = "This popup is a vanilla UIView added to the key window with its own dim overlay — classic Flex-removable layer."
        body.numberOfLines = 0
        body.textColor = .secondaryLabel

        let close = UIButton(type: .system)
        close.setTitle("Close", for: .normal)
        close.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        close.addAction(UIAction { [weak overlay] _ in overlay?.dismissSelf() }, for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [title, body, close])
        stack.axis = .vertical
        stack.spacing = 14
        stack.alignment = .leading
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)

        overlay.addSubview(card)
        NSLayoutConstraint.activate([
            card.centerXAnchor.constraint(equalTo: overlay.centerXAnchor),
            card.centerYAnchor.constraint(equalTo: overlay.centerYAnchor),
            card.widthAnchor.constraint(equalToConstant: 300),
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -20),
        ])
        overlay.present(in: view.window ?? view)
    }

    func showCustomBottomSheet() {
        let overlay = DimOverlay(frame: view.bounds)
        let sheet = UIView()
        sheet.backgroundColor = .systemBackground
        sheet.layer.cornerRadius = 22
        sheet.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        sheet.translatesAutoresizingMaskIntoConstraints = false

        let grip = UIView()
        grip.backgroundColor = .tertiaryLabel
        grip.layer.cornerRadius = 2.5
        grip.translatesAutoresizingMaskIntoConstraints = false

        let title = UILabel()
        title.text = "Share"
        title.font = .systemFont(ofSize: 20, weight: .bold)

        let close = UIButton(type: .system)
        close.setTitle("Done", for: .normal)
        close.addAction(UIAction { [weak overlay] _ in overlay?.dismissSelf() }, for: .touchUpInside)

        let row1 = SheetRow(title: "AirDrop", subtitle: "Nearby devices")
        let row2 = SheetRow(title: "Messages", subtitle: "Send via iMessage")
        let row3 = SheetRow(title: "Mail", subtitle: "Compose an email")
        let rows = UIStackView(arrangedSubviews: [row1, row2, row3])
        rows.axis = .vertical; rows.spacing = 10

        let body = UIStackView(arrangedSubviews: [title, rows, close])
        body.axis = .vertical; body.spacing = 18
        body.translatesAutoresizingMaskIntoConstraints = false

        sheet.addSubview(grip)
        sheet.addSubview(body)
        overlay.addSubview(sheet)

        NSLayoutConstraint.activate([
            sheet.leadingAnchor.constraint(equalTo: overlay.leadingAnchor),
            sheet.trailingAnchor.constraint(equalTo: overlay.trailingAnchor),
            sheet.bottomAnchor.constraint(equalTo: overlay.bottomAnchor),
            sheet.heightAnchor.constraint(equalToConstant: 360),

            grip.topAnchor.constraint(equalTo: sheet.topAnchor, constant: 10),
            grip.centerXAnchor.constraint(equalTo: sheet.centerXAnchor),
            grip.widthAnchor.constraint(equalToConstant: 40),
            grip.heightAnchor.constraint(equalToConstant: 5),

            body.topAnchor.constraint(equalTo: grip.bottomAnchor, constant: 18),
            body.leadingAnchor.constraint(equalTo: sheet.leadingAnchor, constant: 20),
            body.trailingAnchor.constraint(equalTo: sheet.trailingAnchor, constant: -20),
        ])
        overlay.present(in: view.window ?? view)
    }

    func showTopBanner() {
        guard let host = view.window ?? view else { return }
        let banner = UIView()
        banner.backgroundColor = UIColor.systemIndigo
        banner.layer.cornerRadius = 14
        banner.translatesAutoresizingMaskIntoConstraints = false

        let label = UILabel()
        label.text = "  🛈  New message from support"
        label.textColor = .white
        label.font = .systemFont(ofSize: 15, weight: .semibold)
        label.translatesAutoresizingMaskIntoConstraints = false
        banner.addSubview(label)

        host.addSubview(banner)
        NSLayoutConstraint.activate([
            banner.topAnchor.constraint(equalTo: host.safeAreaLayoutGuide.topAnchor, constant: 10),
            banner.leadingAnchor.constraint(equalTo: host.leadingAnchor, constant: 16),
            banner.trailingAnchor.constraint(equalTo: host.trailingAnchor, constant: -16),
            banner.heightAnchor.constraint(equalToConstant: 56),
            label.leadingAnchor.constraint(equalTo: banner.leadingAnchor, constant: 12),
            label.trailingAnchor.constraint(equalTo: banner.trailingAnchor, constant: -12),
            label.centerYAnchor.constraint(equalTo: banner.centerYAnchor),
        ])
        banner.alpha = 0
        UIView.animate(withDuration: 0.25) { banner.alpha = 1 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) {
            UIView.animate(withDuration: 0.25,
                           animations: { banner.alpha = 0 },
                           completion: { _ in banner.removeFromSuperview() })
        }
    }

    func showToast(_ text: String) {
        guard let host = view.window ?? view else { return }
        let toast = UILabel()
        toast.text = "  \(text)  "
        toast.textColor = .white
        toast.backgroundColor = UIColor(white: 0, alpha: 0.85)
        toast.layer.cornerRadius = 20
        toast.layer.masksToBounds = true
        toast.textAlignment = .center
        toast.font = .systemFont(ofSize: 14, weight: .medium)
        toast.translatesAutoresizingMaskIntoConstraints = false
        host.addSubview(toast)
        NSLayoutConstraint.activate([
            toast.centerXAnchor.constraint(equalTo: host.centerXAnchor),
            toast.bottomAnchor.constraint(equalTo: host.safeAreaLayoutGuide.bottomAnchor, constant: -30),
            toast.heightAnchor.constraint(equalToConstant: 40),
            toast.widthAnchor.constraint(lessThanOrEqualTo: host.widthAnchor, multiplier: 0.8),
        ])
        toast.alpha = 0
        UIView.animate(withDuration: 0.25) { toast.alpha = 1 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            UIView.animate(withDuration: 0.3,
                           animations: { toast.alpha = 0 },
                           completion: { _ in toast.removeFromSuperview() })
        }
    }

    func showSideDrawer() {
        let overlay = DimOverlay(frame: view.bounds)
        let drawer = UIView()
        drawer.backgroundColor = .systemBackground
        drawer.translatesAutoresizingMaskIntoConstraints = false
        drawer.layer.cornerRadius = 20
        drawer.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMaxXMaxYCorner]

        let title = UILabel()
        title.text = "Menu"
        title.font = .systemFont(ofSize: 22, weight: .bold)

        let stack = UIStackView(arrangedSubviews: [
            title,
            SheetRow(title: "Profile", subtitle: ""),
            SheetRow(title: "Notifications", subtitle: ""),
            SheetRow(title: "Privacy", subtitle: ""),
            SheetRow(title: "Sign out", subtitle: ""),
        ])
        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false
        drawer.addSubview(stack)

        overlay.addSubview(drawer)
        NSLayoutConstraint.activate([
            drawer.leadingAnchor.constraint(equalTo: overlay.leadingAnchor),
            drawer.topAnchor.constraint(equalTo: overlay.topAnchor),
            drawer.bottomAnchor.constraint(equalTo: overlay.bottomAnchor),
            drawer.widthAnchor.constraint(equalTo: overlay.widthAnchor, multiplier: 0.75),
            stack.topAnchor.constraint(equalTo: drawer.safeAreaLayoutGuide.topAnchor, constant: 24),
            stack.leadingAnchor.constraint(equalTo: drawer.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: drawer.trailingAnchor, constant: -20),
        ])
        overlay.present(in: view.window ?? view)
    }
}

// MARK: - Content views inside popups

private extension MainViewController {

    func presentHosted(_ vc: UIViewController) {
        vc.modalPresentationStyle = .formSheet
        present(vc, animated: true)
    }

    func showTextViewPopup() {
        let vc = DemoHostViewController(title: "UITextView")
        let tv = UITextView()
        tv.text = "This is a UITextView. Try a two-finger long-press on it — LayerKill should pick this exact view as the target. Scroll works. Edit works. You can also triple-tap with two fingers to see the full ancestor hierarchy up to the window."
        tv.font = .systemFont(ofSize: 16)
        tv.isEditable = true
        tv.translatesAutoresizingMaskIntoConstraints = false
        vc.contentView.addSubview(tv)
        NSLayoutConstraint.activate([
            tv.topAnchor.constraint(equalTo: vc.contentView.topAnchor, constant: 20),
            tv.leadingAnchor.constraint(equalTo: vc.contentView.leadingAnchor, constant: 20),
            tv.trailingAnchor.constraint(equalTo: vc.contentView.trailingAnchor, constant: -20),
            tv.bottomAnchor.constraint(equalTo: vc.contentView.bottomAnchor, constant: -20),
        ])
        presentHosted(vc)
    }

    func showScrollViewPopup() {
        let vc = DemoHostViewController(title: "UIScrollView")
        let sv = UIScrollView()
        sv.backgroundColor = .systemGroupedBackground
        sv.translatesAutoresizingMaskIntoConstraints = false
        let inner = UIView()
        inner.backgroundColor = .systemTeal
        inner.translatesAutoresizingMaskIntoConstraints = false
        sv.addSubview(inner)
        vc.contentView.addSubview(sv)
        NSLayoutConstraint.activate([
            sv.topAnchor.constraint(equalTo: vc.contentView.topAnchor),
            sv.leadingAnchor.constraint(equalTo: vc.contentView.leadingAnchor),
            sv.trailingAnchor.constraint(equalTo: vc.contentView.trailingAnchor),
            sv.bottomAnchor.constraint(equalTo: vc.contentView.bottomAnchor),
            inner.topAnchor.constraint(equalTo: sv.contentLayoutGuide.topAnchor),
            inner.leadingAnchor.constraint(equalTo: sv.contentLayoutGuide.leadingAnchor),
            inner.trailingAnchor.constraint(equalTo: sv.contentLayoutGuide.trailingAnchor),
            inner.bottomAnchor.constraint(equalTo: sv.contentLayoutGuide.bottomAnchor),
            inner.widthAnchor.constraint(equalTo: sv.frameLayoutGuide.widthAnchor),
            inner.heightAnchor.constraint(equalToConstant: 2000),
        ])
        presentHosted(vc)
    }

    func showTableViewPopup() {
        let vc = DemoHostViewController(title: "UITableView")
        let tv = BasicTableView()
        tv.translatesAutoresizingMaskIntoConstraints = false
        vc.contentView.addSubview(tv)
        NSLayoutConstraint.activate([
            tv.topAnchor.constraint(equalTo: vc.contentView.topAnchor),
            tv.leadingAnchor.constraint(equalTo: vc.contentView.leadingAnchor),
            tv.trailingAnchor.constraint(equalTo: vc.contentView.trailingAnchor),
            tv.bottomAnchor.constraint(equalTo: vc.contentView.bottomAnchor),
        ])
        presentHosted(vc)
    }

    func showCollectionViewPopup() {
        let vc = DemoHostViewController(title: "UICollectionView")
        let layout = UICollectionViewFlowLayout()
        layout.itemSize = CGSize(width: 90, height: 90)
        layout.minimumInteritemSpacing = 10
        layout.minimumLineSpacing = 10
        let cv = BasicCollectionView(frame: .zero, collectionViewLayout: layout)
        cv.translatesAutoresizingMaskIntoConstraints = false
        vc.contentView.addSubview(cv)
        NSLayoutConstraint.activate([
            cv.topAnchor.constraint(equalTo: vc.contentView.topAnchor),
            cv.leadingAnchor.constraint(equalTo: vc.contentView.leadingAnchor),
            cv.trailingAnchor.constraint(equalTo: vc.contentView.trailingAnchor),
            cv.bottomAnchor.constraint(equalTo: vc.contentView.bottomAnchor),
        ])
        presentHosted(vc)
    }

    func showStackViewPopup() {
        let vc = DemoHostViewController(title: "UIStackView")
        let labels = (1...6).map { i -> UIView in
            let v = UIView()
            v.backgroundColor = UIColor(hue: CGFloat(i) / 6.0, saturation: 0.6, brightness: 0.9, alpha: 1)
            v.layer.cornerRadius = 12
            let lb = UILabel(); lb.text = "Row \(i)"; lb.textColor = .white
            lb.font = .systemFont(ofSize: 17, weight: .semibold)
            lb.translatesAutoresizingMaskIntoConstraints = false
            v.addSubview(lb)
            NSLayoutConstraint.activate([
                lb.centerXAnchor.constraint(equalTo: v.centerXAnchor),
                lb.centerYAnchor.constraint(equalTo: v.centerYAnchor),
                v.heightAnchor.constraint(equalToConstant: 56),
            ])
            return v
        }
        let stack = UIStackView(arrangedSubviews: labels)
        stack.axis = .vertical
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        vc.contentView.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: vc.contentView.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: vc.contentView.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: vc.contentView.trailingAnchor, constant: -20),
        ])
        presentHosted(vc)
    }

    func showBlurPopup() {
        let overlay = DimOverlay(frame: view.bounds)
        overlay.backgroundColor = .clear
        let blur = UIVisualEffectView(effect: UIBlurEffect(style: .systemMaterialDark))
        blur.frame = overlay.bounds
        blur.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        overlay.addSubview(blur)

        let card = UIView()
        card.backgroundColor = .clear
        card.translatesAutoresizingMaskIntoConstraints = false

        let label = UILabel()
        label.text = "Blurred background popup.\nUIVisualEffectView fills the window."
        label.numberOfLines = 0
        label.textAlignment = .center
        label.textColor = .white
        label.font = .systemFont(ofSize: 20, weight: .semibold)

        let close = UIButton(type: .system)
        close.setTitle("Dismiss", for: .normal)
        close.setTitleColor(.white, for: .normal)
        close.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        close.addAction(UIAction { [weak overlay] _ in overlay?.dismissSelf() }, for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [label, close])
        stack.axis = .vertical; stack.spacing = 24; stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)

        overlay.addSubview(card)
        NSLayoutConstraint.activate([
            card.centerXAnchor.constraint(equalTo: overlay.centerXAnchor),
            card.centerYAnchor.constraint(equalTo: overlay.centerYAnchor),
            card.widthAnchor.constraint(equalTo: overlay.widthAnchor, multiplier: 0.7),
            stack.topAnchor.constraint(equalTo: card.topAnchor),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor),
        ])
        overlay.present(in: view.window ?? view)
    }

    func showWebViewPopup() {
        let vc = DemoHostViewController(title: "WKWebView")
        let web = WKWebView()
        web.translatesAutoresizingMaskIntoConstraints = false
        web.loadHTMLString("""
            <html><head><meta name='viewport' content='width=device-width,initial-scale=1'>
            <style>
              body{font-family:-apple-system,system-ui;margin:24px;color:#0b1220;background:#f8fafc;}
              h1{font-size:22px;margin:0 0 8px;}
              p{line-height:1.4;}
              .pill{display:inline-block;background:#4f46e5;color:#fff;padding:6px 10px;border-radius:999px;font-size:13px;}
            </style>
            </head><body>
            <h1>WKWebView popup</h1>
            <p>This is an HTML page hosted inside a WKWebView. <span class='pill'>KILL ME</span></p>
            <p>Two-finger long-press anywhere on this web view to let LayerKill grab it.</p>
            </body></html>
        """, baseURL: nil)
        vc.contentView.addSubview(web)
        NSLayoutConstraint.activate([
            web.topAnchor.constraint(equalTo: vc.contentView.topAnchor),
            web.leadingAnchor.constraint(equalTo: vc.contentView.leadingAnchor),
            web.trailingAnchor.constraint(equalTo: vc.contentView.trailingAnchor),
            web.bottomAnchor.constraint(equalTo: vc.contentView.bottomAnchor),
        ])
        presentHosted(vc)
    }

    func showImageViewPopup() {
        let vc = DemoHostViewController(title: "UIImageView")
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        // Generated placeholder image (no asset catalog dependency).
        let rend = UIGraphicsImageRenderer(size: CGSize(width: 400, height: 400))
        iv.image = rend.image { ctx in
            let g = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                               colors: [UIColor.systemPink.cgColor,
                                        UIColor.systemPurple.cgColor,
                                        UIColor.systemTeal.cgColor] as CFArray,
                               locations: [0, 0.5, 1])!
            ctx.cgContext.drawLinearGradient(g, start: .zero,
                                             end: CGPoint(x: 400, y: 400), options: [])
            let s = "LayerKill" as NSString
            let p = NSMutableParagraphStyle(); p.alignment = .center
            s.draw(in: CGRect(x: 0, y: 170, width: 400, height: 60),
                   withAttributes: [.foregroundColor: UIColor.white,
                                    .font: UIFont.systemFont(ofSize: 48, weight: .heavy),
                                    .paragraphStyle: p])
        }
        vc.contentView.addSubview(iv)
        NSLayoutConstraint.activate([
            iv.topAnchor.constraint(equalTo: vc.contentView.topAnchor),
            iv.leadingAnchor.constraint(equalTo: vc.contentView.leadingAnchor),
            iv.trailingAnchor.constraint(equalTo: vc.contentView.trailingAnchor),
            iv.bottomAnchor.constraint(equalTo: vc.contentView.bottomAnchor),
        ])
        presentHosted(vc)
    }

    func showPickerViewPopup() {
        let vc = DemoHostViewController(title: "UIPickerView")
        let picker = BasicPickerView()
        picker.translatesAutoresizingMaskIntoConstraints = false
        vc.contentView.addSubview(picker)
        NSLayoutConstraint.activate([
            picker.centerXAnchor.constraint(equalTo: vc.contentView.centerXAnchor),
            picker.centerYAnchor.constraint(equalTo: vc.contentView.centerYAnchor),
            picker.widthAnchor.constraint(equalTo: vc.contentView.widthAnchor),
        ])
        presentHosted(vc)
    }

    func showDatePickerPopup() {
        let vc = DemoHostViewController(title: "UIDatePicker")
        let dp = UIDatePicker()
        dp.datePickerMode = .dateAndTime
        if #available(iOS 14.0, *) { dp.preferredDatePickerStyle = .inline }
        dp.translatesAutoresizingMaskIntoConstraints = false
        vc.contentView.addSubview(dp)
        NSLayoutConstraint.activate([
            dp.centerXAnchor.constraint(equalTo: vc.contentView.centerXAnchor),
            dp.centerYAnchor.constraint(equalTo: vc.contentView.centerYAnchor),
            dp.widthAnchor.constraint(equalTo: vc.contentView.widthAnchor, multiplier: 0.9),
        ])
        presentHosted(vc)
    }
}

// MARK: - Overlays

private extension MainViewController {

    func showActivitySpinner() {
        let overlay = DimOverlay(frame: view.bounds)
        let spinner = UIActivityIndicatorView(style: .large)
        spinner.color = .white
        spinner.translatesAutoresizingMaskIntoConstraints = false
        spinner.startAnimating()
        let label = UILabel()
        label.text = "Loading…"
        label.textColor = .white
        label.font = .systemFont(ofSize: 15, weight: .medium)
        let stack = UIStackView(arrangedSubviews: [spinner, label])
        stack.axis = .vertical; stack.spacing = 10; stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        overlay.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: overlay.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: overlay.centerYAnchor),
        ])
        overlay.present(in: view.window ?? view)
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { overlay.dismissSelf() }
    }

    func showProgressBar() {
        let overlay = DimOverlay(frame: view.bounds)
        let card = UIView()
        card.backgroundColor = .systemBackground
        card.layer.cornerRadius = 14
        card.translatesAutoresizingMaskIntoConstraints = false

        let label = UILabel()
        label.text = "Uploading…"
        label.font = .systemFont(ofSize: 15, weight: .semibold)

        let pv = UIProgressView(progressViewStyle: .default)
        pv.progress = 0

        let stack = UIStackView(arrangedSubviews: [label, pv])
        stack.axis = .vertical; stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)

        overlay.addSubview(card)
        NSLayoutConstraint.activate([
            card.centerXAnchor.constraint(equalTo: overlay.centerXAnchor),
            card.centerYAnchor.constraint(equalTo: overlay.centerYAnchor),
            card.widthAnchor.constraint(equalToConstant: 280),
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 18),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 18),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -18),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -18),
        ])
        overlay.present(in: view.window ?? view)

        var p: Float = 0
        Timer.scheduledTimer(withTimeInterval: 0.08, repeats: true) { timer in
            p += 0.02
            pv.setProgress(p, animated: true)
            if p >= 1.0 { timer.invalidate(); overlay.dismissSelf() }
        }
    }

    func showBlockingLoader() {
        let overlay = DimOverlay(frame: view.bounds)
        overlay.backgroundColor = UIColor(white: 0, alpha: 0.75)
        let spinner = UIActivityIndicatorView(style: .large)
        spinner.color = .white
        spinner.translatesAutoresizingMaskIntoConstraints = false
        spinner.startAnimating()
        overlay.addSubview(spinner)
        NSLayoutConstraint.activate([
            spinner.centerXAnchor.constraint(equalTo: overlay.centerXAnchor),
            spinner.centerYAnchor.constraint(equalTo: overlay.centerYAnchor),
        ])
        overlay.present(in: view.window ?? view)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { overlay.dismissSelf() }
    }

    func showDropShadowCard() {
        let overlay = DimOverlay(frame: view.bounds)
        let card = UIView()
        card.backgroundColor = .systemBackground
        card.layer.cornerRadius = 16
        card.layer.shadowColor = UIColor.systemPurple.cgColor
        card.layer.shadowOpacity = 0.55
        card.layer.shadowRadius = 30
        card.layer.shadowOffset = CGSize(width: 0, height: 20)
        card.translatesAutoresizingMaskIntoConstraints = false

        let label = UILabel()
        label.text = "Card with a big drop shadow."
        label.numberOfLines = 0
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 18, weight: .semibold)
        label.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(label)

        let close = UIButton(type: .system)
        close.setTitle("Close", for: .normal)
        close.translatesAutoresizingMaskIntoConstraints = false
        close.addAction(UIAction { [weak overlay] _ in overlay?.dismissSelf() }, for: .touchUpInside)
        card.addSubview(close)

        overlay.addSubview(card)
        NSLayoutConstraint.activate([
            card.centerXAnchor.constraint(equalTo: overlay.centerXAnchor),
            card.centerYAnchor.constraint(equalTo: overlay.centerYAnchor),
            card.widthAnchor.constraint(equalToConstant: 260),
            card.heightAnchor.constraint(equalToConstant: 160),
            label.topAnchor.constraint(equalTo: card.topAnchor, constant: 30),
            label.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            label.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
            close.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16),
            close.centerXAnchor.constraint(equalTo: card.centerXAnchor),
        ])
        overlay.present(in: view.window ?? view)
    }

    func showScreenMirroringWarning() {
        let overlay = DimOverlay(frame: view.bounds)
        overlay.backgroundColor = UIColor(red: 0.07, green: 0.09, blue: 0.14, alpha: 0.97)
        let icon = UILabel()
        icon.text = "🔒"
        icon.font = .systemFont(ofSize: 60)
        let title = UILabel()
        title.text = "Screen mirroring detected"
        title.textColor = .white
        title.font = .systemFont(ofSize: 22, weight: .bold)
        title.textAlignment = .center
        let body = UILabel()
        body.text = "For your security, the app is disabled while mirroring is active. Disconnect to continue."
        body.textColor = UIColor(white: 1, alpha: 0.7)
        body.font = .systemFont(ofSize: 15)
        body.numberOfLines = 0
        body.textAlignment = .center

        let dismiss = UIButton(type: .system)
        dismiss.setTitle("Dismiss", for: .normal)
        dismiss.setTitleColor(.systemRed, for: .normal)
        dismiss.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        dismiss.addAction(UIAction { [weak overlay] _ in overlay?.dismissSelf() }, for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [icon, title, body, dismiss])
        stack.axis = .vertical; stack.spacing = 18; stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        overlay.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: overlay.leadingAnchor, constant: 40),
            stack.trailingAnchor.constraint(equalTo: overlay.trailingAnchor, constant: -40),
            stack.centerYAnchor.constraint(equalTo: overlay.centerYAnchor),
        ])
        overlay.present(in: view.window ?? view)
    }
}

// MARK: - RASP-style popups

private extension MainViewController {

    enum RASPKind { case jailbreak, screenRecord, debugger, sessionExpired, transactionBlocked }

    func showRASPAlert(_ kind: RASPKind) {
        let (icon, title, body, cta) = { () -> (String, String, String, String) in
            switch kind {
            case .jailbreak:
                return ("⚠️", "Jailbreak detected",
                        "This device appears to be jailbroken. For your safety the app cannot run here.",
                        "Close app")
            case .screenRecord:
                return ("🛑", "Screen recording in progress",
                        "Please stop screen recording to continue using the app.",
                        "OK")
            case .debugger:
                return ("🧪", "Debugger attached",
                        "A debugger is attached to the process. The session will now end.",
                        "End session")
            case .sessionExpired:
                return ("⏳", "Session expired",
                        "You've been signed out for inactivity. Please sign in again.",
                        "Sign in")
            case .transactionBlocked:
                return ("⛔️", "Transaction blocked",
                        "Our fraud system flagged this transaction. It has not been processed.",
                        "Dismiss")
            }
        }()

        let overlay = DimOverlay(frame: view.bounds)
        overlay.backgroundColor = UIColor(white: 0, alpha: 0.55)

        let card = UIView()
        card.backgroundColor = .systemBackground
        card.layer.cornerRadius = 20
        card.translatesAutoresizingMaskIntoConstraints = false

        let iconLabel = UILabel(); iconLabel.text = icon; iconLabel.font = .systemFont(ofSize: 48)
        iconLabel.textAlignment = .center
        let titleLabel = UILabel(); titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 20, weight: .bold); titleLabel.textAlignment = .center
        let bodyLabel = UILabel(); bodyLabel.text = body
        bodyLabel.numberOfLines = 0; bodyLabel.textAlignment = .center
        bodyLabel.textColor = .secondaryLabel
        bodyLabel.font = .systemFont(ofSize: 15)

        let btn = UIButton(type: .system)
        btn.setTitle(cta, for: .normal)
        btn.backgroundColor = .systemRed
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        btn.layer.cornerRadius = 12
        btn.heightAnchor.constraint(equalToConstant: 48).isActive = true
        btn.addAction(UIAction { [weak overlay] _ in overlay?.dismissSelf() }, for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [iconLabel, titleLabel, bodyLabel, btn])
        stack.axis = .vertical; stack.spacing = 14
        stack.setCustomSpacing(18, after: bodyLabel)
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)
        overlay.addSubview(card)

        NSLayoutConstraint.activate([
            card.centerXAnchor.constraint(equalTo: overlay.centerXAnchor),
            card.centerYAnchor.constraint(equalTo: overlay.centerYAnchor),
            card.widthAnchor.constraint(equalTo: overlay.widthAnchor, multiplier: 0.82),
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 24),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 22),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -22),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -22),
        ])
        overlay.present(in: view.window ?? view)
    }
}

// MARK: - Container controllers

private extension MainViewController {

    func showFullScreenModal() {
        let vc = DemoHostViewController(title: "Full-screen modal")
        vc.modalPresentationStyle = .fullScreen
        present(vc, animated: true)
    }

    func showNavigationStackModal() {
        let root = DemoHostViewController(title: "Page 1")
        let push = UIButton(type: .system)
        push.setTitle("Push page 2", for: .normal)
        push.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        push.translatesAutoresizingMaskIntoConstraints = false
        push.addAction(UIAction { [weak root] _ in
            let p2 = DemoHostViewController(title: "Page 2")
            root?.navigationController?.pushViewController(p2, animated: true)
        }, for: .touchUpInside)
        root.contentView.addSubview(push)
        NSLayoutConstraint.activate([
            push.centerXAnchor.constraint(equalTo: root.contentView.centerXAnchor),
            push.centerYAnchor.constraint(equalTo: root.contentView.centerYAnchor),
        ])
        let nav = UINavigationController(rootViewController: root)
        nav.modalPresentationStyle = .fullScreen
        present(nav, animated: true)
    }

    func showTabBarModal() {
        let tab = UITabBarController()
        tab.viewControllers = [
            tabItem("Home", "house.fill", bg: .systemIndigo),
            tabItem("Search", "magnifyingglass", bg: .systemTeal),
            tabItem("Profile", "person.crop.circle.fill", bg: .systemPink),
        ]
        tab.modalPresentationStyle = .fullScreen
        present(tab, animated: true)
    }

    private func tabItem(_ title: String, _ systemName: String, bg: UIColor) -> UIViewController {
        let vc = DemoHostViewController(title: title)
        vc.contentView.backgroundColor = bg.withAlphaComponent(0.15)
        if #available(iOS 13.0, *) {
            vc.tabBarItem = UITabBarItem(title: title, image: UIImage(systemName: systemName), tag: 0)
        } else {
            vc.tabBarItem = UITabBarItem(title: title, image: nil, tag: 0)
        }
        return vc
    }

    func showPageSheetModal() {
        let vc = DemoHostViewController(title: "Page sheet")
        vc.modalPresentationStyle = .pageSheet
        if #available(iOS 15.0, *), let sheet = vc.sheetPresentationController {
            sheet.detents = [.medium(), .large()]
            sheet.prefersGrabberVisible = true
        }
        present(vc, animated: true)
    }
}

// MARK: - Shared building blocks

/// Semi-transparent overlay that holds the custom popup; dismisses on background tap.
private final class DimOverlay: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = UIColor(white: 0, alpha: 0.45)
        alpha = 0
        let bg = UITapGestureRecognizer(target: self, action: #selector(bgTapped(_:)))
        addGestureRecognizer(bg)
    }
    required init?(coder: NSCoder) { fatalError() }

    func present(in host: UIView) {
        translatesAutoresizingMaskIntoConstraints = false
        host.addSubview(self)
        NSLayoutConstraint.activate([
            leadingAnchor.constraint(equalTo: host.leadingAnchor),
            trailingAnchor.constraint(equalTo: host.trailingAnchor),
            topAnchor.constraint(equalTo: host.topAnchor),
            bottomAnchor.constraint(equalTo: host.bottomAnchor),
        ])
        UIView.animate(withDuration: 0.2) { self.alpha = 1 }
    }
    @objc private func bgTapped(_ gr: UITapGestureRecognizer) {
        let p = gr.location(in: self)
        // Only dismiss on taps outside the content.
        for sv in subviews where sv.frame.contains(p) { return }
        dismissSelf()
    }
    func dismissSelf() {
        UIView.animate(withDuration: 0.2,
                       animations: { self.alpha = 0 },
                       completion: { _ in self.removeFromSuperview() })
    }
}

/// Reused host VC with a navigation bar and a safe-area content view.
private final class DemoHostViewController: UIViewController {
    let contentView = UIView()
    init(title: String) {
        super.init(nibName: nil, bundle: nil)
        self.title = title
    }
    required init?(coder: NSCoder) { fatalError() }
    override func viewDidLoad() {
        super.viewDidLoad()
        if #available(iOS 13.0, *) { view.backgroundColor = .systemBackground }
        else { view.backgroundColor = .white }
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .close, target: self, action: #selector(close))
        contentView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(contentView)
        NSLayoutConstraint.activate([
            contentView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
        ])
        if navigationController == nil {
            // Add a simple close button if we aren't in a nav controller.
            let close = UIButton(type: .system)
            close.setTitle("Close", for: .normal)
            close.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
            close.translatesAutoresizingMaskIntoConstraints = false
            close.addAction(UIAction { [weak self] _ in self?.dismiss(animated: true) }, for: .touchUpInside)
            view.addSubview(close)
            NSLayoutConstraint.activate([
                close.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
                close.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            ])
        }
    }
    @objc private func close() { dismiss(animated: true) }
}

private final class SheetRow: UIView {
    init(title: String, subtitle: String) {
        super.init(frame: .zero)
        backgroundColor = .secondarySystemBackground
        layer.cornerRadius = 12
        let t = UILabel(); t.text = title
        t.font = .systemFont(ofSize: 17, weight: .semibold)
        let s = UILabel(); s.text = subtitle
        s.font = .systemFont(ofSize: 13); s.textColor = .secondaryLabel
        let stack = UIStackView(arrangedSubviews: subtitle.isEmpty ? [t] : [t, s])
        stack.axis = .vertical; stack.spacing = 2
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            heightAnchor.constraint(greaterThanOrEqualToConstant: 52),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor),
        ])
    }
    required init?(coder: NSCoder) { fatalError() }
}

private final class BasicTableView: UITableView, UITableViewDataSource, UITableViewDelegate {
    init() {
        super.init(frame: .zero, style: .insetGrouped)
        dataSource = self
        delegate   = self
        register(UITableViewCell.self, forCellReuseIdentifier: "c")
    }
    required init?(coder: NSCoder) { fatalError() }
    func numberOfSections(in tableView: UITableView) -> Int { 2 }
    func tableView(_ t: UITableView, titleForHeaderInSection s: Int) -> String? { s == 0 ? "Recent" : "All items" }
    func tableView(_ t: UITableView, numberOfRowsInSection s: Int) -> Int { s == 0 ? 3 : 20 }
    func tableView(_ t: UITableView, cellForRowAt ip: IndexPath) -> UITableViewCell {
        let cell = t.dequeueReusableCell(withIdentifier: "c", for: ip)
        cell.textLabel?.text = "Item \(ip.section),\(ip.row)"
        cell.accessoryType = .disclosureIndicator
        return cell
    }
}

private final class BasicCollectionView: UICollectionView, UICollectionViewDataSource {
    override init(frame: CGRect, collectionViewLayout layout: UICollectionViewLayout) {
        super.init(frame: frame, collectionViewLayout: layout)
        dataSource = self
        backgroundColor = .systemGroupedBackground
        contentInset = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)
        register(UICollectionViewCell.self, forCellWithReuseIdentifier: "c")
    }
    required init?(coder: NSCoder) { fatalError() }
    func collectionView(_ cv: UICollectionView, numberOfItemsInSection section: Int) -> Int { 24 }
    func collectionView(_ cv: UICollectionView, cellForItemAt ip: IndexPath) -> UICollectionViewCell {
        let cell = cv.dequeueReusableCell(withReuseIdentifier: "c", for: ip)
        cell.contentView.subviews.forEach { $0.removeFromSuperview() }
        cell.contentView.backgroundColor = UIColor(hue: CGFloat(ip.item) / 24.0,
                                                   saturation: 0.6, brightness: 0.95, alpha: 1)
        cell.contentView.layer.cornerRadius = 14
        let lb = UILabel(frame: cell.contentView.bounds)
        lb.textAlignment = .center
        lb.textColor = .white
        lb.font = .systemFont(ofSize: 18, weight: .heavy)
        lb.text = "\(ip.item + 1)"
        cell.contentView.addSubview(lb)
        return cell
    }
}

private final class BasicPickerView: UIPickerView, UIPickerViewDataSource, UIPickerViewDelegate {
    private let items = ["Red", "Green", "Blue", "Cyan", "Magenta", "Yellow", "Teal", "Indigo"]
    override init(frame: CGRect) {
        super.init(frame: frame)
        dataSource = self
        delegate   = self
    }
    required init?(coder: NSCoder) { fatalError() }
    func numberOfComponents(in pickerView: UIPickerView) -> Int { 2 }
    func pickerView(_ pv: UIPickerView, numberOfRowsInComponent c: Int) -> Int { items.count }
    func pickerView(_ pv: UIPickerView, titleForRow row: Int, forComponent c: Int) -> String? { items[row] }
}

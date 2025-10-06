public import UIKit
import Combine

open class CommonViewController:
    UIViewController,
    PresentationEventsNotifyingViewController
{

    // MARK: - Constructors

    public init() {
        super.init(nibName: nil, bundle: nil)
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Public Methods

    open override func viewDidLoad() {
        super.viewDidLoad()
        setupViews()
        setupConstraints()
        setupLogic()
    }

    open func setupViews() {

    }

    open func setupConstraints() {

    }

    open func setupLogic() {

    }

    open override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if shouldCallViewWillAppearOnce {
            shouldCallViewWillAppearOnce = false
            viewWillAppearOnce(animated)
        }
        presentationEventsListenerViewWillAppear(animated: animated)
    }

    open func viewWillAppearOnce(_ animated: Bool) {

    }

    open override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if shouldCallViewDidAppearOnce {
            shouldCallViewDidAppearOnce = false
            viewDidAppearOnce(animated)
        }
        presentationEventsListenerViewDidAppear(animated: animated)
    }

    open func viewDidAppearOnce(_ animated: Bool) {

    }

    open override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        presentationEventsListenerViewWillDisappear(animated: animated)
    }

    open override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        presentationEventsListenerViewDidDisappear(animated: animated)
    }

    open override func present(
        _ viewControllerToPresent: UIViewController,
        animated flag: Bool,
        completion: (() -> Void)? = nil
    ) {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        super.present(viewControllerToPresent, animated: flag, completion: completion)
    }

    // MARK: - Private Properties

    private var shouldCallViewWillAppearOnce = true
    private var shouldCallViewDidAppearOnce = true

}

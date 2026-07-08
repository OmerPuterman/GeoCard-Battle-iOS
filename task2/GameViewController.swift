import UIKit

enum AppState { case menu, playing, result }

struct Card {
    let imageName: String
    let strength: Int
    let isRed: Bool
}

class GameViewController: UIViewController, LocationManagerDelegate {
    
    // MARK: - IBOutlets (חיווטים ל-Storyboard)
    // מסכי אב (Views שמכילים את האלמנטים של כל מצב)
    @IBOutlet weak var menuContainerView: UIView!
    @IBOutlet weak var gameContainerView: UIView!
    @IBOutlet weak var resultContainerView: UIView!
    
    // רכיבי תפריט
    @IBOutlet weak var nameTextField: UITextField!
    @IBOutlet weak var locationStatusLabel: UILabel!
    @IBOutlet weak var startButton: UIButton!
    
    // רכיבי משחק
    @IBOutlet weak var roundLabel: UILabel!
    @IBOutlet weak var userScoreLabel: UILabel!
    @IBOutlet weak var pcScoreLabel: UILabel!
    
    // קלפי שחקן
    @IBOutlet weak var userCardSuitImage: UIImageView!
    @IBOutlet weak var userCardValueLabel: UILabel!
    
    // קלפי מחשב
    @IBOutlet weak var pcCardSuitImage: UIImageView!
    @IBOutlet weak var pcCardValueLabel: UILabel!
    
    // רכיבי תוצאה
    @IBOutlet weak var winnerNameLabel: UILabel!
    @IBOutlet weak var finalScoreLabel: UILabel!
    
    // MARK: - משתני לוגיקה
    var currentState: AppState = .menu
    var locationManager: LocationManager?
    
    var userScore = 0
    var pcScore = 0
    var currentRound = 0
    var deck: [Card] = []
    
    var gameTimer: Timer?
    var secondsInCurrentRound = 0
    var isGameActive = false
    
    // UserDefaults לשמירת השם (במקום @AppStorage)
    let shadowNameKey = "savedUserName"

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupLifecycleObservers()
        generateFullDeck()
        loadSavedName()
        
        locationStatusLabel.text = "Waiting for GPS..."
        startButton.isHidden = true // נפתח רק כשהשם והמיקום מוכנים
        
        locationManager = LocationManager()
        locationManager?.delegate = self
        
        updateUIState()
    }
    
    // MARK: - ניהול מחזור חיים (החלפה של ScenePhase)
    func setupLifecycleObservers() {
        NotificationCenter.default.addObserver(self, selector: #selector(appMovedToBackground), name: UIApplication.willResignActiveNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(appMovedToForeground), name: UIApplication.didBecomeActiveNotification, object: nil)
    }
    
    @objc func appMovedToBackground() {
        guard isGameActive else { return }
        gameTimer?.invalidate()
        SoundManager.shared.pauseBackgroundMusic()
    }
    
    @objc func appMovedToForeground() {
        guard isGameActive else { return }
        SoundManager.shared.resumeBackgroundMusic()
        startTimer()
    }
    
    // MARK: - Location Delegate
    func didUpdateLocationStatus(side: String) {
        DispatchQueue.main.async {
            self.locationStatusLabel.text = "Location: \(side)"
            self.checkFormCompletion()
        }
    }
    
    @IBAction func nameTextFieldChanged(_ sender: UITextField) {
        checkFormCompletion()
    }
    
    func checkFormCompletion() {
        let hasName = !(nameTextField.text?.isEmpty ?? true)
        let hasLocation = locationStatusLabel.text != "Waiting for GPS..."
        startButton.isHidden = !(hasName && hasLocation)
    }
    
    func loadSavedName() {
        if let savedName = UserDefaults.standard.string(forKey: shadowNameKey), !savedName.isEmpty {
            nameTextField.text = savedName
        }
    }
    
    // MARK: - לוגיקת המשחק
    func generateFullDeck() {
        let suits = ["suit.spade.fill", "suit.heart.fill", "suit.club.fill", "suit.diamond.fill"]
        deck.removeAll()
        for suit in suits {
            let isRed = (suit == "suit.heart.fill" || suit == "suit.diamond.fill")
            for strength in 2...14 {
                deck.append(Card(imageName: suit, strength: strength, isRed: isRed))
            }
        }
    }
    
    @IBAction func startButtonTapped(_ sender: UIButton) {
        // שמירת השם
        if let name = nameTextField.text {
            UserDefaults.standard.set(name, forKey: shadowNameKey)
        }
        
        userScore = 0
        pcScore = 0
        currentRound = 0
        currentState = .playing
        updateUIState()
        
        SoundManager.shared.playBackgroundMusic()
        startNewRound()
    }
    
    func startNewRound() {
        if currentRound >= 10 {
            finishGame()
            return
        }
        currentRound += 1
        secondsInCurrentRound = 0
        
        roundLabel.text = "Round \(currentRound) / 10"
        userScoreLabel.text = "Score: \(userScore)"
        pcScoreLabel.text = "Score: \(pcScore)"
        
        // ירידה למצב מוסתר (קלפים הפוכים)
        setCardsFaceDown()
        
        isGameActive = true
        startTimer()
    }
    
    func startTimer() {
        gameTimer?.invalidate()
        gameTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.handleTimerTick()
        }
    }
    
    func handleTimerTick() {
        secondsInCurrentRound += 1
        
        if secondsInCurrentRound == 1 {
            revealCards()
        } else if secondsInCurrentRound == 4 {
            setCardsFaceDown()
        } else if secondsInCurrentRound >= 5 {
            gameTimer?.invalidate()
            startNewRound()
        }
    }
    
    func setCardsFaceDown() {
        userCardSuitImage.image = UIImage(systemName: "questionmark.circle.fill")
        userCardSuitImage.tintColor = .systemGray
        userCardValueLabel.text = ""
        
        pcCardSuitImage.image = UIImage(systemName: "questionmark.circle.fill")
        pcCardSuitImage.tintColor = .systemGray
        pcCardValueLabel.text = ""
    }
    
    func revealCards() {
            guard let userCard = deck.randomElement(), let pcCard = deck.randomElement() else { return }
            
            SoundManager.shared.playEffect(soundName: "flip")
            
            // תצוגת קלף שחקן
            userCardSuitImage.image = UIImage(systemName: userCard.imageName)
            userCardSuitImage.tintColor = userCard.isRed ? .systemRed : .label
            userCardValueLabel.text = getCardStringValue(userCard.strength)
            userCardValueLabel.textColor = userCard.isRed ? .systemRed : .label
            
            // תצוגת קלף מחשב
            pcCardSuitImage.image = UIImage(systemName: pcCard.imageName)
            pcCardSuitImage.tintColor = pcCard.isRed ? .systemRed : .label
            pcCardValueLabel.text = getCardStringValue(pcCard.strength)
            pcCardValueLabel.textColor = pcCard.isRed ? .systemRed : .label
            
            // חישוב ניקוד
            if userCard.strength > pcCard.strength {
                userScore += 1
            } else if pcCard.strength > userCard.strength {
                pcScore += 1
            }
            
            userScoreLabel.text = "Score: \(userScore)"
            pcScoreLabel.text = "Score: \(pcScore)"
        }
    
    func getCardStringValue(_ strength: Int) -> String {
        switch strength {
        case 11: return "J"
        case 12: return "Q"
        case 13: return "K"
        case 14: return "A"
        default: return "\(strength)"
        }
    }
    
    func finishGame() {
        isGameActive = false
        gameTimer?.invalidate()
        SoundManager.shared.pauseBackgroundMusic()
        SoundManager.shared.playEffect(soundName: "win")
        
        let userName = nameTextField.text ?? "Player"
        winnerNameLabel.text = "Winner: \(userScore > pcScore ? userName : "PC")"
        finalScoreLabel.text = "Final Score: \(max(userScore, pcScore))"
        
        currentState = .result
        updateUIState()
    }
    
    @IBAction func backToMenuTapped(_ sender: UIButton) {
        currentState = .menu
        updateUIState()
    }
    
    // MARK: - ניהול מצבי מסך (הסתרת / הצגת אלמנטים)
    func updateUIState() {
        menuContainerView.isHidden = (currentState != .menu)
        gameContainerView.isHidden = (currentState != .playing)
        resultContainerView.isHidden = (currentState != .result)
    }
}

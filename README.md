# TravelBuddy

**Discover places worth visiting. Save your favourites. Plan the next stop.**

**CSCI 3101U — Mobile Devices · Ontario Tech University · Fall 2026**  
**Project stage:** Part 3 — Final Project Submission  
**Last Updated:** December 6, 2026  
**Primary demonstration platform:** Android emulator / Android phone

TravelBuddy is a Flutter application designed for travellers who want to discover nearby attractions, explore places of interest, save favourite destinations, and organize upcoming visits through a centralized mobile application.

The final application brings together location-based attraction discovery, keyword search, attraction details, external directions, locally saved favourites, recently viewed attractions, trip planning, budget management, personal visit notes, customizable Android notifications, and adjustable application appearance settings.

TravelBuddy allows users to move through a connected travel-planning experience, from discovering an attraction to planning a visit, receiving reminders, and documenting their experience afterward.

> **Final project build:** TravelBuddy is a mobile coursework application rather than a commercial travel or booking service. External information may vary depending on location, internet connectivity, permissions, and API availability.

## Contents

- [Explore the app](#explore-the-app)
- [Feature status](#feature-status)
- [Required course functionality](#required-course-functionality)
- [Technology stack](#technology-stack)
- [Get started](#get-started)
- [Test account and permissions](#test-account-and-permissions)
- [Suggested evaluation walkthrough](#suggested-evaluation-walkthrough)
- [Project structure](#project-structure)
- [Testing](#automated-test-coverage)
- [Data sources and limitations](#data-sources-and-limitations)
- [Team and development status](#team-and-development-status)
- [Submission contents](#submission-contents)
- [Generative AI acknowledgement](#generative-ai-acknowledgement)

## Explore the app

### Discover nearby attractions

The **Home** tab provides users with access to recently viewed attractions, keyword-based search, and location-based attraction discovery.

Tap **Find Nearby Attractions** to request the device's current location and retrieve geographically nearby places through Wikipedia's GeoSearch API.

The application:

- Requests nearby geographical articles within a 5 km radius.
- Retrieves up to 25 nearby results.
- Filters and organizes results using available geographical information.
- Displays attraction distances and orders nearby results by distance.
- Retrieves available Wikipedia thumbnails rather than relying exclusively on predefined attraction images.
- Provides loading indicators, empty-result messages, and error feedback when information cannot be retrieved.

Users can also search for destinations directly by entering an attraction or location name into the search field. Keyword search retrieves up to 20 Wikipedia matches and filters out results without geographical coordinates.

Unlike nearby discovery, keyword search does not require GPS permission.

Attraction cards provide access to:

- Attraction name and available location information.
- Attraction images or fallback placeholders.
- Distance information when available.
- Favourite controls.
- Attraction details.
- An **Add to trip** calendar button.

*Original checkpoint screenshots illustrating the attraction discovery interface:*

<p>
  <img src="screenshots_for_readme/home.png" alt="TravelBuddy Home screen with search field, Find Nearby Attractions button and attraction cards" width="260">
  <img src="screenshots_for_readme/nearby_attractions.png" alt="Nearby attractions found in Oshawa after tapping Find Nearby Attractions" width="260">
</p>

### View attraction details and directions

Selecting an attraction opens a scrollable detail sheet containing additional information about the selected destination.

**Place information (HTTP).** The application sends HTTP requests to OpenStreetMap **Nominatim** and the **Wikipedia REST summary API** to retrieve available attraction information.

Where available, the attraction details include:

- A weekly **opening-hours table** with the current day highlighted.
- An **Open now / Closed now** indicator.
- Address and location information.
- Phone number and website.
- Wikipedia descriptions and image information.
- External contact and information links.
- Previously recorded personal visit notes.

Common OpenStreetMap opening-hours formats, such as `Mo-Fr 09:00-17:00; Su off` and `24/7`, are parsed into readable schedules. Overnight opening intervals are also supported. Unsupported formats are displayed as raw text.

The application displays a loading indicator while information is being retrieved and provides a **Retry** option when network requests fail.

When online opening hours are unavailable, fallback hours may be displayed and identified as not confirmed online.

Fetched attraction details are cached in memory and stored using `shared_preferences`, allowing previously opened attractions to retain available information when the device loses internet connectivity.

**External directions and contact links.** The **Get Directions** button opens an external Google Maps search using the destination's location information. Available phone numbers, websites, and Wikipedia links can also be opened through compatible external applications.

Contact information remains selectable, and accessibility labels and theme-aware colours improve the usability of the attraction details interface.

*Original checkpoint screenshot illustrating the attraction details interface:*

<img src="screenshots_for_readme/attraction_details.PNG" alt="Attraction detail sheet with place information and opening hours" width="260">

### Save favourite places

Tap the heart icon on an attraction to save or remove it from the user's favourites.

The **Favourites** tab provides a centralized collection of saved attractions that can be reopened or added to the Trip Planner.

The final implementation includes:

- Persistent storage of complete attraction records rather than only attraction names.
- Support for saving dynamically discovered attractions.
- Restoration of saved attraction information after restarting the application.
- SnackBar feedback when attractions are saved or removed.
- An optional Android local notification when an attraction is saved.
- Favourite-state recovery when a storage operation fails.

These improvements allow users to retain dynamically discovered places without having to repeat their original attraction search.

*Original checkpoint screenshot illustrating saved favourites:*

<img src="screenshots_for_readme/favorites.PNG" alt="Favourites tab with saved attractions" width="260">

### Recently viewed attractions

The final Home screen includes a **Recently viewed** section that provides quick access to previously explored attractions.

TravelBuddy stores the three most recently opened unique attractions in a local SQLite database.

The functionality includes:

- Automatically recording attractions when their details are opened.
- Moving an existing attraction to the top of the history when it is revisited.
- Retaining attraction information and available images.
- Preventing duplicate attraction names from appearing in the recent history.
- Restoring recently viewed attractions after an application restart.
- Allowing users to reopen attractions without repeating the original search.

An empty-state message is displayed when no attractions have been viewed.

Recently viewed storage operates independently of favourite storage, allowing users to revisit attractions without necessarily saving them as favourites.

### Plan visits and manage a budget

The **Trip Planner** tab allows users to organize future visits and manage their travel plans.

Users can:

- Create a planned visit with a title, destination, date, time, optional planning notes, and an optional planned cost.
- Add attractions directly from discovery results or saved favourites.
- Use integrated date and time pickers.
- Edit and delete existing visits.
- View upcoming visits in chronological order.
- Expand a separate **Past visits** section.
- Mark upcoming visits as completed.
- Rename their trip.
- Set and adjust their overall trip budget.
- Retain saved trip information after restarting the application.

The visit editor includes required-field validation, future-date validation, confirmation controls, and validation for non-negative planned costs.

The final budget-management interface replaces the original illustrative **$35-per-visit** estimate with user-entered planned costs.

The budget interface displays:

- The total allocated trip budget.
- The combined planned costs of stored visits.
- Remaining budget or over-budget amounts.
- A visual budget progress indicator.

These amounts are manually entered planning estimates rather than live attraction prices, booking costs, or actual expense tracking.

*Original checkpoint screenshots illustrating the Trip Planner and visit creation interface:*

<p>
  <img src="screenshots_for_readme/trip_planner.PNG" alt="Trip Planner with upcoming visit cards and budget" width="260">
  <img src="screenshots_for_readme/visit_dialog.png" alt="Plan a visit dialog with title, destination, date and time fields" width="260">
</p>

### Receive customizable trip reminders

The original trip reminder functionality has been expanded into a configurable, multi-stage Android notification system.

Users can configure reminders for each planned visit:

| Reminder | Available options |
| --- | --- |
| First reminder | 60 or 90 minutes before the visit |
| Second reminder | 30 minutes before the visit |
| Final reminder | 5 minutes before the visit |

Each reminder can be enabled or disabled independently.

Reminder preferences are stored alongside their associated planned visit and restored when the application restarts.

The notification system also includes:

- Scheduling multiple reminders for an individual visit.
- Scheduling only reminder times that are still in the future.
- Cancelling previous reminders when a visit is edited.
- Rescheduling reminders when a visit's time or preferences change.
- Cancelling associated reminders when a visit is deleted or marked completed.
- Stable notification identifiers to prevent duplicate scheduled reminder slots.
- Android notification permission handling.
- A prominent notification channel with requested sound and vibration.
- A **View trip** notification action intended to open the relevant visit in the Trip Planner.

Upcoming visit cards display a human-readable countdown showing the remaining time until a planned visit.

The application also includes a foreground reminder banner that:

- Appears when an upcoming reminder becomes due while the application is active.
- Can be manually dismissed.
- Automatically disappears after eight seconds.
- Provides a **View trip** action associated with the relevant planned visit.

The **Send test notification** and **Preview in-app reminder banner** controls support evaluation of the notification interface.

TravelBuddy uses Android **local notifications**, not remote cloud-based push notifications. Actual delivery timing and notification presentation depend on Android permissions, notification channel settings, and device power-management behaviour.

*Original checkpoint screenshot illustrating Android trip notification functionality:*

<img src="screenshots_for_readme/trip_reminder.PNG" alt="Android notification shade showing a TravelBuddy trip reminder" width="260">

Additional implementation documentation is available in the repository:

[Trip Reminder Upgrade — Development Documentation](docs/BRANDON_NOTIFICATION_UPGRADE.md)

### Record personal visit notes

TravelBuddy's original ratings and reviews functionality has evolved into a private, visit-based notes system.

Rather than publishing public-style attraction reviews, users can document their personal experiences after visiting an attraction.

To create a visit note:

1. Open **Trip Planner**.
2. Mark a planned visit as completed, or select an elapsed visit from **Past visits**.
3. Expand the **Past visits** section.
4. Select **Add visit note**.
5. Enter a personal rating, written experience, and optional photos.
6. Save the visit note.

The visit-note functionality supports:

- Personal 1–5 star ratings.
- Validated written notes between 10 and 500 characters.
- Up to four optional photos.
- Camera and gallery image selection.
- Removing selected photos before saving.
- Confirmation before discarding unsaved changes.
- Viewing saved photo attachments.
- Deleting notes with confirmation.
- Persistent local storage of note information and photo files.

When users reopen an attraction, its details interface displays **Your visit notes**, allowing them to reference previous experiences.

Up to three recent notes are displayed within the attraction details, with an option to view the complete collection.

Visit notes are stored locally and associated with attraction names. They are private records for the device's user rather than publicly published reviews.

### Customize the application

The application includes a navigation drawer and working appearance settings.

The navigation drawer provides access to:

- Home.
- Favourites.
- Trip Planner.
- Settings.

Under **Settings**, users can customize:

| Setting | Functionality |
| --- | --- |
| Dark mode | Switch between light and dark application themes |
| Text size | Select Normal or Large application text |

The Large text option applies a text scale of approximately 1.18.

Appearance preferences are stored locally and restored when the application restarts.

The final application also incorporates usability improvements through:

- Theme-aware colours and interface components.
- Accessibility labels on selected interactive controls.
- Tooltips and clearer action labels.
- Improved empty-state messages.
- More consistent navigation.
- Improved feedback following user actions.
- Loading and error states for network-based information.

### Earlier development features

During the mid-course development stage, TravelBuddy included a public-style local ratings and reviews system and a demonstration-based Live Activity Status feature.

These features contributed to the application's early development but were subsequently revised as the final project scope evolved.

The original ratings and reviews system was replaced by private visit notes. The final application retains personal ratings and optional photo attachments, but no longer provides aggregated public-style ratings, reviewer names, star-based review filters, or public review sorting.

The demonstration-based Live Activity Status feature was removed rather than presenting simulated crowd information as a final travel-planning feature. No verified real-time crowd-data provider is integrated into the final application.

The following screenshots are retained as historical documentation of the group's earlier implementation work. They do not represent active features of the final application.

<p>
  <img src="screenshots_for_readme/attraction_reviews.PNG" alt="Historical attraction reviews interface with aggregated rating and star breakdown" width="260">
  <img src="screenshots_for_readme/write_review.png" alt="Historical write-review form with rating, text and attached photo" width="260">
  <img src="screenshots_for_readme/activity_demo.PNG" alt="Historical demonstration-based Live Activity Status interface" width="260">
</p>

## Feature status

The following table describes the functionality integrated into the final application source code.

Features that depend on external services, device permissions, or native Android behaviour remain subject to the limitations described in the Testing and Data Sources sections.

| Area | Final state | Where to find it / scope |
| --- | --- | --- |
| Home and destination cards | **Implemented** | Home tab; attraction cards, search results, recently viewed attractions and empty states |
| Nearby attraction discovery | **Implemented** | Home → Find Nearby Attractions; GPS and Wikipedia GeoSearch |
| Keyword-based search | **Implemented** | Home search field; geographical Wikipedia search results |
| Attraction details | **Implemented** | Attraction details sheet; descriptions, contact information, loading and retry states |
| Opening hours | **Implemented** | Weekly opening-hours table, current-day highlighting and Open now / Closed now indicators |
| External directions | **Implemented** | Attraction details → Get Directions; external Google Maps search |
| External contact links | **Implemented** | Attraction details; available phone, website and Wikipedia links |
| Favourites | **Implemented** | Heart controls, Favourites tab and complete attraction-record persistence |
| Recently viewed | **Implemented** | Home; SQLite-backed history of three recently opened attractions |
| Trip Planner | **Implemented** | Create, edit, delete and organize planned visits |
| Visit validation | **Implemented** | Required fields, date/time selection and planned-cost validation |
| Budget management | **Implemented** | User-entered visit costs, budget totals, remaining amounts and progress indicator |
| Visit history | **Implemented** | Upcoming and Past visits sections |
| Visit completion | **Implemented** | Mark visits completed and cancel their associated reminders |
| Private visit notes | **Implemented** | Past visits → Add visit note; attraction-specific note history |
| Photo attachments | **Implemented** | Camera/gallery attachments for private visit notes |
| Android local notifications | **Implemented** | Favourite-save notifications, test notifications and scheduled trip reminders |
| Multi-stage reminders | **Implemented** | Configurable 60/90, 30 and 5-minute reminders |
| Reminder preferences | **Implemented** | Individual reminder controls persisted with each visit |
| Reminder rescheduling and cancellation | **Implemented** | Update, delete and complete planned visits |
| Upcoming visit countdown | **Implemented** | Countdown displayed on upcoming visit cards |
| Foreground reminder banner | **Implemented** | In-app reminder overlay and preview control |
| Notification interaction | **Implemented** | View trip action and visit-focus integration; native delivery requires device verification |
| Navigation drawer | **Implemented** | Home, Favourites, Trip Planner and Settings |
| Dark mode | **Implemented** | Settings; persistent application theme |
| Adjustable text size | **Implemented** | Settings; Normal and Large text options |
| SnackBar feedback | **Implemented** | Favourite actions, trip actions and other user interactions |
| Local storage | **Implemented** | Favourites, trips, visit notes, settings and recently viewed attractions |
| Offline access | **Implemented** | Previously cached attraction details and locally stored records; new searches require internet |
| Error handling | **Implemented** | Network retry states, validation, empty states and selected storage-error recovery |

## Required course functionality

TravelBuddy integrates the required CSCI 3101U mobile application functionalities into its main user workflow.

| Required functionality | Screen / user action | Implementation |
| --- | --- | --- |
| Multiple screens and navigation | Home, Favourites, Trip Planner, Settings, attraction details and visit-note screens | Bottom navigation, navigation drawer, routes, dialogs and modal sheets |
| Dialogs and pickers | Create or edit a visit, select a date/time, delete a record, attach a photo | Flutter dialogs, date/time pickers, confirmation dialogs and image selection |
| Notifications | Save a favourite, configure a planned visit, receive or preview a reminder | `flutter_local_notifications`, timezone-based scheduling, Android permissions and reminder preferences |
| SnackBars | Save/remove favourites and perform trip-related actions | Flutter `ScaffoldMessenger` feedback |
| Local storage | Save attractions, create trips, record visit notes, change settings and restart the application | `shared_preferences`, SQLite and application document storage |
| HTTP requests | Search for attractions and open attraction details | Wikipedia GeoSearch, Wikipedia keyword search, Wikipedia REST summary and OpenStreetMap Nominatim |

### Additional functionality

Beyond the required course features, TravelBuddy includes:

- Device geolocation.
- Persistent SQLite recently viewed history.
- External Google Maps integration.
- Network image caching.
- Weekly opening-hours tables.
- User-configurable multi-stage notifications.
- Upcoming visit countdowns.
- Foreground reminder banners.
- Trip budget calculations.
- Camera and gallery attachments.
- Personal visit history and notes.
- Persistent dark mode and text-size settings.
- Automated unit and widget tests.

## Technology stack

| Layer | Technology used in this repository |
| --- | --- |
| App and UI | **Flutter**, **Dart**, Material 3 |
| State and navigation | `StatefulWidget`, `ChangeNotifier`, navigation drawer, bottom navigation, sheets and dialogs |
| Geolocation | `geolocator` |
| HTTP and attraction discovery | `http`; Wikipedia GeoSearch and keyword search APIs |
| Additional attraction information | OpenStreetMap **Nominatim** and Wikipedia REST summary API |
| Persistent local data | `shared_preferences` |
| Recently viewed database | SQLite through `sqflite` and `path` |
| Photo storage | Application document storage through `path_provider` |
| Image loading and caching | `cached_network_image` |
| Camera and gallery | `image_picker` |
| External directions and contact links | `url_launcher` |
| Android notifications | `flutter_local_notifications` |
| Timezone-aware scheduling | `flutter_timezone`, `timezone` |
| Tests and code checks | `flutter_test`, `flutter_lints`, `flutter analyze` |
| Android build configuration | Kotlin, Gradle and Android SDK |

The `pubspec.yaml` specifies **Dart SDK `^3.13.3`**.

Use an installed Flutter version whose bundled Dart SDK meets that constraint. The command `flutter --version` displays the installed Flutter and Dart versions.

The Android project includes Kotlin Gradle configuration and Gradle wrapper files under `travelbuddy/android/`.

The Android build configuration uses Java/Kotlin 17, a compile SDK of at least 35, and core-library desugaring to support notification functionality.

## Get started

TravelBuddy is developed using Flutter and Dart.

The **required evaluation target is Android**, and the application can be built from either **macOS** or **Windows** using Android Studio and an Android emulator or physical Android device.

### Prerequisites (both platforms)

- [Flutter SDK](https://docs.flutter.dev/get-started/install) installed, with `flutter/bin` added to the system `PATH`.
- A Flutter release that bundles a Dart SDK compatible with the project's `^3.13.3` requirement.
- [Android Studio](https://developer.android.com/studio), including the Flutter and Dart plugins.
- Android SDK and Android SDK command-line tools.
- A configured Android Virtual Device (AVD) or physical Android phone.
- [Git](https://git-scm.com/downloads) if cloning the GitHub repository.
- Internet connectivity for downloading dependencies and retrieving attraction information.
- Device location services enabled when testing nearby attraction discovery.

> **GitHub project directory:** The repository contains a nested Flutter application. Open and run commands from `Mobile_Devices_TravelBuddy/travelbuddy/`, the folder containing `pubspec.yaml`, rather than the repository root.
>
> **Part 3 submission ZIP:** If evaluating the course submission rather than cloning GitHub, extract the ZIP and open the `code/` directory containing `pubspec.yaml`. Skip the `git clone` command.

### macOS — Installation and launch

**1. Prepare Flutter and Android Studio**

1. Install the Flutter SDK using the [official macOS instructions](https://docs.flutter.dev/get-started/install/macos).
2. Add Flutter's `bin` directory to your shell's `PATH`.
3. Restart Terminal if the PATH configuration has changed.
4. Install Android Studio and its Flutter/Dart plugins.
5. Open **Tools → Device Manager**.
6. Create or select an Android emulator, such as a Pixel device.
7. Start the emulator using the play button.
8. Open Terminal or Android Studio's built-in terminal and run:

   ```bash
   flutter --version
   flutter doctor
   flutter doctor --android-licenses
   ```

Accept the Android SDK licences when prompted and resolve any Android toolchain issues reported by `flutter doctor`.

**2. Clone and open the project**

```bash
cd ~
git clone https://github.com/EbaadAwan/Mobile_Devices_TravelBuddy.git
cd Mobile_Devices_TravelBuddy/travelbuddy
flutter pub get
```

If the repository is already cloned, skip `git clone` and navigate directly to the existing `travelbuddy` directory.

If using the submitted course ZIP, navigate to its `code/` directory instead:

```bash
cd code
flutter pub get
```

You can also select **Open** in Android Studio and choose the folder containing `pubspec.yaml`.

**3. Run on an Android emulator or device**

```bash
flutter devices
flutter run
```

Choose an Android emulator or connected Android device if Flutter lists multiple targets.

To specify an emulator directly, use the device identifier returned by `flutter devices`:

```bash
flutter run -d emulator-5554
```

`emulator-5554` is an example identifier and may differ on another computer.

Alternatively, select the Android emulator in Android Studio's device dropdown, open `lib/main.dart`, and click **Run ▶**.

### Windows — Installation and launch

**1. Prepare Flutter and Android Studio**

1. Install the Flutter SDK using the [official Windows instructions](https://docs.flutter.dev/get-started/install/windows).
2. Extract Flutter into a writable directory, for example `C:\src\flutter`.
3. Add `C:\src\flutter\bin` to the Windows user **Path** environment variable.
4. Reopen PowerShell or Android Studio after changing Path.
5. Install Android Studio and its Flutter/Dart plugins.
6. Open **Tools → Device Manager**, create or select an Android emulator, and start it.
7. Open PowerShell or Android Studio's terminal and run:

   ```powershell
   flutter --version
   flutter doctor
   flutter doctor --android-licenses
   ```

Accept the Android SDK licences and resolve any Android toolchain issues reported by `flutter doctor`.

**2. Clone and open the project**

```powershell
cd $HOME
git clone https://github.com/EbaadAwan/Mobile_Devices_TravelBuddy.git
cd .\Mobile_Devices_TravelBuddy\travelbuddy
flutter pub get
```

If the repository is already cloned, skip `git clone` and navigate to the existing `travelbuddy` folder.

If using the submitted course ZIP, navigate to its `code/` directory instead:

```powershell
cd .\code
flutter pub get
```

The project can also be opened through Android Studio's **Open** action.

**3. Run on an Android emulator or device**

```powershell
flutter devices
flutter run
```

Choose an Android target when prompted.

To specify a device directly, replace the example identifier with the identifier reported by `flutter devices`:

```powershell
flutter run -d emulator-5554
```

Alternatively, select the emulator in Android Studio's device dropdown, open `lib/main.dart`, and click **Run ▶**.

### Running on a physical Android phone (macOS or Windows)

1. Enable Developer options on the Android phone.
2. Enable **USB debugging**.
3. Connect the phone to the computer using USB.
4. Approve the debugging authorization prompt on the phone.
5. Verify that the phone is detected:

   ```bash
   flutter devices
   ```

6. Run the application using the device's identifier:

   ```bash
   flutter run -d DEVICE_ID
   ```

Replace `DEVICE_ID` with the actual identifier.

Allow location and notification permissions when testing the associated functionality.

### Optional browser preview (macOS or Windows)

```bash
flutter run -d chrome --web-port=3000
```

If compilation succeeds, open `http://localhost:3000`.

The browser preview is optional and is not the required evaluation platform.

Native Android notifications, SQLite functionality, and file/photo operations may behave differently or be unsupported in the browser.

The complete application workflow should be evaluated using an Android emulator or physical Android device.

### Troubleshooting

| Symptom | Suggested check |
| --- | --- |
| `flutter` is not recognized | Verify that Flutter's `bin` directory is in the system PATH and restart the terminal |
| `git` is not recognized | Install Git or use the extracted submission ZIP |
| No Android device listed | Start the emulator, rerun `flutter devices`, and inspect `flutter doctor` |
| Gradle cannot build | Check Android SDK installation, available disk space, and reported toolchain errors |
| Dependencies fail to install | Check internet connectivity and confirm that the Dart SDK satisfies `pubspec.yaml` |
| Nearby attractions cannot be found | Enable location services, grant location permission, and verify internet connectivity |
| Emulator location is incorrect | Use Android Emulator Extended Controls to configure a test location |
| Keyword search returns no results | Try a different attraction or location name; results must have geographical coordinates |
| Attraction details do not load | Check internet connectivity and select Retry |
| Attraction images are missing | Wikipedia images may be unavailable; fallback images are displayed |
| Notifications do not appear | Enable Android notification permission, check channel settings and confirm the reminder time is still in the future |
| Notifications arrive late | Android may delay inexact alarms because of power-management restrictions |
| Camera/gallery is unavailable | Verify the emulator's camera configuration and relevant device permissions |
| External links fail to open | Ensure a compatible browser, maps application or phone application is available |
| Unexpected behaviour after dependency changes | Run `flutter clean`, followed by `flutter pub get` |

## Test account and permissions

**No login or registration is required. No test credentials are needed.**

The TA can launch TravelBuddy and access the application directly through its Home screen.

No separate backend account, database server, Firebase project, paid service subscription, or private API key is required.

### Application permissions

| Access | Why it is requested | What to do during evaluation |
| --- | --- | --- |
| Location | Discover geographically nearby attractions | Enable location services and grant location permission |
| Internet | Retrieve Wikipedia/Nominatim information and network images | Keep the device connected to the internet |
| Android notifications | Display favourite alerts and scheduled visit reminders | Grant notification permission when prompted |
| Camera/photo library | Attach optional photos to private visit notes | Allow access when testing image attachments |
| Device boot handling | Supports Android rescheduling of local notifications following supported restart events | No separate user permission prompt is normally required |

### External services and API setup

| Service | Purpose | Setup required |
| --- | --- | --- |
| Wikipedia GeoSearch | Nearby attraction discovery | No API key required |
| Wikipedia keyword search | Search for geographically identified attractions | No API key required |
| Wikipedia REST summary | Attraction descriptions and image information | No API key required |
| OpenStreetMap Nominatim | Address, opening hours and available contact information | No API key required |
| Google Maps | External destination search | No Maps SDK or application API key required |
| Local SQLite database | Recently viewed attraction history | Initialized locally by the application |
| Shared preferences | Application settings and saved user records | Initialized locally by the application |

Public external services may return incomplete information, impose usage limitations, or become temporarily unavailable.

## Suggested evaluation walkthrough

The following walkthrough demonstrates the main user workflow and the required course functionalities.

### 1. Discover attractions

- Launch TravelBuddy and open Home.
- Inspect the Recently viewed section.
- Enter an attraction name into the search field.
- Clear the search and select **Find Nearby Attractions**.
- Allow location permission.
- Observe geographically nearby results, images and available distances.

This demonstrates navigation, geolocation, HTTP requests, loading states and search functionality.

### 2. Explore attraction details

- Open an attraction from the search results.
- Inspect its description, opening hours, address and available contact information.
- Select **Get Directions** to open an external Google Maps search.
- Return to Home.
- Confirm that the attraction appears in Recently viewed.

This demonstrates API integration, external application interaction and persistent recent-history storage.

### 3. Save favourite attractions

- Tap the heart icon on an attraction.
- Observe the SnackBar feedback and optional local notification.
- Navigate to **Favourites**.
- Confirm that the selected attraction appears.
- Reopen or remove the attraction.

This demonstrates navigation, SnackBars, notifications and local storage.

### 4. Create and manage a planned visit

- Open the Trip Planner.
- Select **Create a Visit** or **Add from favourites**.
- Attempt to save invalid or incomplete information to inspect validation.
- Enter a valid title and destination.
- Select a future date and time using the pickers.
- Enter optional planning notes and a planned cost.
- Configure reminder preferences.
- Save the visit.

Inspect the upcoming visit card, countdown and budget interface.

Adjust the trip budget and observe the remaining or over-budget amount.

### 5. Evaluate notifications and reminders

- Create a visit at least 95 minutes in the future to make all reminder options eligible for scheduling.
- Select the desired 60/90, 30 and 5-minute reminder options.
- Save the visit and inspect the scheduling feedback.
- Edit the visit and change its time or reminder preferences.
- Select **Send test notification**.
- Select **Preview in-app reminder banner**.
- Interact with the **View trip** action.

For a shorter reminder-delivery test, create a separate visit approximately 6–8 minutes in the future with the five-minute reminder enabled.

Actual Android notification delivery can be delayed by inexact alarm scheduling.

A scheduling confirmation establishes that registration was attempted; it does not by itself establish successful native delivery.

### 6. Complete a visit and record an experience

- Mark a planned visit as completed.
- Expand **Past visits**.
- Select **Add visit note**.
- Enter a personal star rating and written experience.
- Optionally attach a photo.
- Save the visit note.
- Reopen the corresponding attraction.
- Inspect **Your visit notes** and the complete notes list.

This demonstrates form validation, image selection, persistent user-created content and information shared across different screens.

### 7. Customize the interface

- Open the navigation drawer.
- Select **Settings**.
- Enable dark mode.
- Change the text size to Large.
- Navigate between the main application screens to inspect the settings.

This demonstrates adjustable UI settings and accessibility-related functionality.

### 8. Verify local persistence

Close and restart TravelBuddy.

Confirm that the following data is restored:

- Favourite attractions.
- Recently viewed attractions.
- Planned and completed visits.
- Planned visit costs and trip budget.
- Reminder preferences.
- Private visit notes and photo attachments.
- Dark mode and text-size preferences.

### 9. Evaluate offline support and error handling

- Open an attraction while connected to the internet.
- Allow its available details to load.
- Disable the network connection.
- Reopen the previously viewed or saved attraction.
- Inspect cached information and fallback behaviour.
- Attempt a new search to observe network-related feedback.
- Restore connectivity and retry.

## Project structure

The top-level GitHub repository contains the `travelbuddy/` Flutter application.

## How It Works

TravelBuddy uses Flutter screens for discovery, reviews, and trip planning. Its services fetch attraction data, save information on the device, and schedule Android reminders.

```mermaid
flowchart TD
    Traveller([Traveller])

    subgraph App["TravelBuddy · Flutter app"]
        Shell["App shell"]

        subgraph UI["Screens and features"]
            Discovery["Attraction discovery"]
            Reviews["Attraction details and reviews"]
            Planner["Trip planner"]
        end

        subgraph Services["Services and storage"]
            Nearby["Nearby attractions service"]
            Details["Attraction details service"]
            Local[("On-device storage")]
            Reminders["Travel notification service"]
        end
    end

    Traveller --> Shell
    Shell --> Discovery
    Shell --> Planner

    Discovery -->|Find nearby places| Nearby
    Discovery -->|Open an attraction| Reviews
    Discovery -->|Save favourites and recent views| Local
    Reviews -->|Load place information| Details
    Reviews -->|Save reviews and cache details| Local
    Planner -->|Save plans and visit notes| Local
    Planner -->|Schedule reminders| Reminders

    Nearby -->|Find pages near device coordinates| Wikipedia["Wikipedia"]
    Details -->|Fetch descriptions and photos| Wikipedia
    Details -->|Look up address and opening hours| OSM["OpenStreetMap Nominatim"]
    Reminders -->|Deliver local notifications| Android["Android"]
```

### Finding Nearby Attractions

```mermaid
sequenceDiagram
    actor User as Traveller
    participant App as Discovery screen
    participant Location as Device location
    participant Nearby as Nearby attractions service
    participant Wiki as Wikipedia

    User->>App: Tap Find Nearby Attractions
    App->>Location: Request permission and location

    alt Location is available
        Location-->>App: Return coordinates
        App->>Nearby: Search near these coordinates
        Nearby->>Wiki: Request nearby pages
        Wiki-->>Nearby: Return nearby places
        Nearby-->>App: Return attraction results
        App-->>User: Display attraction cards
    else Location is unavailable
        Location-->>App: Return a location or permission error
        App-->>User: Show location feedback
    end
```

## Project Structure

```text
Mobile_Devices_TravelBuddy-main/
├── README.md                    # Main project documentation
├── docs/
│   └── BRANDON_NOTIFICATION_UPGRADE.md
├── screenshots_for_readme/      # Screenshots used in this README
│   ├── home.png
│   ├── nearby_attractions.png
│   ├── attraction_details.PNG
│   ├── attraction_reviews.PNG
│   ├── favorites.PNG
│   ├── trip_planner.PNG
│   ├── trip_reminder.PNG
│   ├── activity_demo.PNG
│   ├── visit_dialog.png
│   └── write_review.png
└── travelbuddy/                 # Flutter application
    ├── lib/
    │   ├── main.dart            # App entry point
    │   ├── app.dart             # App configuration
    │   ├── app_shell.dart       # Main navigation and shared app layout
    │   ├── features/
    │   │   ├── discovery/       # Destination data
    │   │   ├── reminders/       # Reminder banners, scheduling, and visit countdown
    │   │   └── trips/           # Trip plans, planner screen, and reminder preferences
    │   ├── screens/             # Discovery and review screens
    │   ├── services/            # Attraction data, reviews, favourites,
    │   │                        # settings, recent views, and notifications
    │   ├── theme/               # App colours and styling
    │   └── widgets/             # Reusable destination, attraction, and review UI
    ├── test/                    # Flutter tests for trips, reminders,
    │                            # favourites, reviews, and widgets
    ├── android/                 # Android platform configuration
    ├── ios/                     # iOS platform configuration
    ├── web/                     # Web platform configuration
    ├── linux/                   # Linux platform configuration
    ├── macos/                   # macOS platform configuration
    ├── windows/                 # Windows platform configuration
    ├── pubspec.yaml             # Flutter dependencies and project metadata
    ├── pubspec.lock             # Resolved dependency versions
    └── analysis_options.yaml    # Dart analysis settings
```

Run Flutter commands from the `travelbuddy/` directory, which contains `pubspec.yaml`.
```

### Application architecture

The final application has been modularized to separate its interface, application state, data models, storage and service functionality.

| Component | Responsibility |
| --- | --- |
| `main.dart` | Application entry point |
| `app.dart` | Material application, theme configuration, settings and reminder overlay |
| `app_shell.dart` | Navigation, favourites coordination and application-level interactions |
| `features/discovery/` | Destination data model and discovery-related information |
| `features/trips/` | Visit models, planner interface, forms, reminder preferences and trip persistence |
| `features/reminders/` | Reminder scheduling calculations, countdowns, foreground banners and visit-focus handling |
| `screens/` | Discovery and personal visit-note interfaces |
| `services/` | API integrations, local storage, attraction information and notification services |
| `theme/` | Shared application appearance configuration |
| `widgets/` | Reusable attraction, details and visit-note interface components |
| `test/` | Automated unit and widget tests |

The `review_screens.dart`, `review_service.dart`, and `review_widgets.dart` filenames remain from earlier development but now support the private visit-note experience.

The application's required evaluation platform is **Android**. Other platform directories are included as Flutter project scaffolding and do not establish complete cross-platform feature support.

## Testing

TravelBuddy includes automated tests covering significant application models, scheduling calculations, local-storage behaviour and interface components.

From the Flutter application directory, run:

```bash
flutter pub get
flutter analyze
flutter test
```

### Automated test coverage

| Test file | Coverage |
| --- | --- |
| `favorites_store_test.dart` | Persistence of complete favourite destination records using mocked preferences |
| `reminder_schedule_test.dart` | Default reminder options, stable notification identifiers, configurable lead times, disabled reminders, expired reminder times and JSON compatibility |
| `reviews_and_hours_test.dart` | Weekly opening-hours parsing, 24-hour schedules, overnight hours, unsupported formats and relative-time labels |
| `trip_plan_test.dart` | Visit serialization, stable identity, planned costs and completion timestamps |
| `visit_countdown_test.dart` | Human-readable upcoming visit countdowns and elapsed time cases |
| `visit_note_test.dart` | Personal visit-note serialization and photo-path persistence |
| `widget_test.dart` | Application shell, main navigation, recently viewed heading and appearance controls |

### Running focused tests

To evaluate the reminder and countdown logic:

```bash
flutter test test/reminder_schedule_test.dart test/visit_countdown_test.dart
```

To evaluate trip and visit-note models:

```bash
flutter test test/trip_plan_test.dart test/visit_note_test.dart
```

To evaluate local favourite storage:

```bash
flutter test test/favorites_store_test.dart
```

To evaluate opening-hours parsing:

```bash
flutter test test/reviews_and_hours_test.dart
```

### Android evaluation scenarios

The following scenarios are recommended for final-device verification:

| Scenario | Expected behaviour |
| --- | --- |
| Nearby attraction discovery | Location permission is handled and available geographical results are displayed |
| Keyword search | Relevant geographical matches are returned |
| Invalid visit creation | Validation prevents incomplete or invalid submissions |
| Favourite persistence | Saved attractions remain available after restarting |
| Trip persistence | Saved upcoming and completed visits remain available |
| Budget calculations | User-entered costs update planned totals and remaining budget |
| Reminder scheduling | Enabled future reminder slots are registered |
| Reminder editing | Previous schedules are cancelled and new eligible slots are registered |
| Reminder deletion/completion | Associated reminders are cancelled |
| Notification interaction | View trip attempts to open and focus the relevant visit |
| Recently viewed persistence | Recent attraction history remains available |
| Visit-note persistence | Notes, personal ratings and photo paths are restored |
| Appearance persistence | Dark mode and text-size preferences are restored |
| Offline attraction information | Previously cached information may remain available |
| Network error handling | Loading failures produce appropriate feedback or retry options |

### Testing and verification status

The November 9 checkpoint documentation recorded testing using a Pixel 9 Android emulator with Android 17/API 37 and Flutter 3.47.4.

The final source snapshot contains seven automated test suites covering the functionality described above.

The final documentation review verified the presence and implementation of these tests through source-code inspection. A fresh execution of the complete final test suite and Android build was not performed as part of that documentation review.

Native notification delivery, cold-start notification interaction, device permission prompts, external API responses, image selection, accessibility and full restart persistence require Android-device verification.

Automated scheduling tests do not independently establish actual operating-system notification delivery.

## Data sources and limitations

- **Nearby attractions:** Wikipedia GeoSearch uses the device's current coordinates to retrieve nearby geographical articles. Results vary according to location, internet connectivity and available Wikipedia information.

- **Keyword search:** Wikipedia search results are filtered to geographically identified articles. Results are not necessarily limited to commercial tourist attractions, and keyword results may not include distance information.

- **Attraction details:** OpenStreetMap Nominatim and Wikipedia provide information when available. Addresses, phone numbers, websites and descriptions may be incomplete or outdated.

- **Opening hours:** Opening-hour information comes from community-maintained OpenStreetMap data. Common formats and overnight intervals are supported, while unsupported formats are displayed as raw text. Public-holiday rules and distant time-zone differences may affect the accuracy of the Open now / Closed now indicator. Fallback hours are not independently verified online.

- **Images:** Attraction images depend on Wikipedia and network-image availability. Placeholder images may appear when a photograph cannot be retrieved.

- **External directions:** Google Maps integration opens an external search rather than providing an embedded map or independent turn-by-turn routing system. Some attraction location descriptions may not identify an exact postal address.

- **Ratings:** TravelBuddy no longer presents aggregated public-style user reviews. Personal visit-note ratings represent the device user's own experiences.

- **Offline support:** Previously cached attraction information and locally saved records may remain accessible without internet connectivity. New attraction searches and uncached API information require a network connection.

- **Local persistence:** Favourites, trips, visit-note metadata and application settings are stored using shared preferences. Recently viewed attractions use SQLite, while attached visit-note photos are stored in the application's documents directory.

- **Data identity:** Certain records use attraction names as identifiers. Different attractions with identical names may therefore share or conflict with associated records.

- **Data synchronization:** User-created content remains on the device. TravelBuddy does not provide account-based synchronization, cloud backup or shared reviews across multiple devices.

- **Historical data migration:** Earlier local reviews are not automatically migrated into private visit notes. The recent-history database also recreates its table during the implemented version upgrade.

- **Budget management:** Planned costs are manually entered estimates. Budget totals include all stored visits, including past or completed visits. TravelBuddy does not retrieve live ticket prices, process payments or track actual expenses.

- **Notifications:** TravelBuddy uses local Android notifications rather than Firebase Cloud Messaging, email or other remote notification services.

- **Reminder accuracy:** Reminder scheduling uses inexact Android alarms. Delivery may be delayed or suppressed by Android power management, notification settings, Do Not Disturb or denied permissions.

- **Foreground banners:** In-app reminder banners require the application process to be active. The foreground banner and Android operating-system notification are independent and may both appear.

- **Reminder migration:** Visits created under the earlier single-reminder implementation may need to be edited and saved again to register the newer multi-stage reminders.

- **Notification edge cases:** Editing a completed future-dated visit may register future reminders again. Notification interaction while Settings is open and cold-start visit focusing should be checked during final Android evaluation.

- **Crowd information:** The demonstration-based Live Activity Status feature was discontinued. The final application does not provide real-time crowd measurements.

- **Platform support:** Android is the required evaluation platform. Complete iOS, desktop and browser feature compatibility has not been established.

## Team and development status

| Contributor | Responsibility area |
| --- | --- |
| Abdul Jawad Syed | Location permissions, geolocation, nearby attraction discovery, external API integration, improvements to the Find Nearby Attractions action and external Google Maps directions integration |
| Brandon D'sa | Trip Planner, visit creation and management, trip/favourite notifications, multi-stage reminder scheduling, customizable reminder preferences, cancellation and rescheduling, foreground reminder banners, upcoming visit countdowns, notification interaction, automated reminder tests and notification documentation |
| Daniel Grgic | Attraction details, external information APIs, opening-hours parsing, historical ratings and reviews, contact links, accessibility labels, dark-mode compatibility, rating-display improvements, error handling, automated tests and original README screenshots |
| Ebaadurrub Awan | Favourites, local storage, offline caching, SQLite recently viewed attractions, improved favourite persistence, private visit notes, visit completion, budget redesign, dark mode, text-size settings, application architecture and modularization |
| Levent Cakir | UI/UX design, navigation, attraction presentation, user-feedback improvements, keyword search and revised attraction discovery interfaces |

### Development since the November 9 checkpoint

The final application builds upon the substantial working version developed for the mid-course project check-in.

Significant developments include:

- Replacing the inactive keyword-search interface with functional attraction searching.
- Improving nearby attraction discovery and external directions.
- Introducing SQLite-backed recently viewed attractions.
- Improving persistence of dynamically discovered favourites.
- Expanding the original Trip Planner with visit completion and personal visit history.
- Replacing illustrative visit costs with user-entered budget information.
- Introducing customizable multi-stage reminders and reminder preferences.
- Adding foreground reminder banners and upcoming visit countdowns.
- Improving attraction details, contact links and error handling.
- Replacing public-style local reviews with private visit notes.
- Introducing persistent dark mode and adjustable text size.
- Restructuring the application into separate feature, screen, service and widget components.
- Expanding automated testing coverage.
- Removing the demonstration-based Live Activity Status feature.

### Historical contributions

Earlier development contributions remain part of the group's project history even when their associated functionality was subsequently redesigned or retired.

Brandon D'sa originally implemented the demonstration-based Live Activity Status feature alongside the Trip Planner and notification functionality.

Daniel Grgic originally implemented local ratings and reviews, review aggregation, and attraction information functionality.

These contributions are acknowledged as part of TravelBuddy's development history, while the active feature table reflects the functionality available in the final application.

### Selected development milestones

| Date | Contributor | Development milestone |
| --- | --- | --- |
| November 3, 2026 | Brandon D'sa | Initial Trip Planner, Android notification and Activity Status implementation |
| November 7, 2026 | Ebaadurrub Awan | Local favourites, offline attraction caching and save feedback |
| November 9, 2026 | All group members | Mid-course project checkpoint |
| November 13, 2026 | Brandon D'sa | Multi-stage reminders, countdowns, configurable preferences and notification improvements |
| November 14, 2026 | Abdul Jawad Syed | Nearby attraction improvements and Google Maps integration |
| November 28, 2026 | Levent Cakir | UI and usage-feedback improvements |
| November 29, 2026 | Ebaadurrub Awan | Appearance settings and source-code modularization |
| December 1, 2026 | Daniel Grgic | Attraction details, accessibility, contact links, error handling and testing improvements |
| December 4, 2026 | Ebaadurrub Awan | Local storage, recent history, private visit notes, visit completion and budget improvements |
| December 6, 2026 | All group members | Part 3 final project submission |

**Current milestone:** Part 3 — Final Project Submission.

**Final project deadline:** December 6, 2026.

The application documentation reflects the supplied main-branch source snapshot ending at commit `b4c916dac7ed1c5a601c2bf3f77abf53ddb753b8`.

Individual contribution explanations and additional project development details are also required in the final project report.

## Submission contents

In accordance with the CSCI 3101U Part 3 Final Submission Guide, the final course submission consists of four required deliverables.

| Item | What it contains |
| --- | --- |
| `README.md` | Application overview, build/run instructions, evaluation walkthrough, permissions, external service requirements and generative AI acknowledgement |
| `code/` | Complete final Flutter source code and required project files |
| `report/` | Final project report in PDF format |
| `video/` | Final application demonstration in MP4 format |

The course submission package should follow the required naming convention and directory structure:

```text
GroupXX_TravelBuddy_Final.zip
├── README.md
├── screenshots_for_readme/
├── report/
│   └── GroupXX_FinalReport.pdf
├── video/
│   └── GroupXX_FinalDemo.mp4
└── code/
    ├── lib/
    ├── android/
    ├── ios/
    ├── test/
    ├── analysis_options.yaml
    ├── pubspec.yaml
    └── pubspec.lock
```

`GroupXX` represents the group's assigned course number.

The screenshots directory is additional supporting documentation retained so that the README images can render when the submission is extracted. The Flutter source folder should contain all required runtime and platform files.

### Final report

The final report should document:

1. Application overview, target users and main workflow.
2. Mapping of required course features and additional functionality.
3. Updated application architecture and design diagram.
4. Changes since Part 2 and responses to project feedback.
5. Testing procedures and known limitations.
6. Individual contribution explanations written by each group member.

### Final demonstration video

The demonstration video must:

- Show the final submitted application running on an Android phone or emulator.
- Demonstrate the complete application workflow and every required course functionality.
- Include narration or readable on-screen captions.
- Be submitted in MP4 format.
- Be no longer than five minutes.
- Be no larger than 200 MB.

### Preparing the source-code folder

Before creating the final course submission ZIP, run the following command from the Flutter application directory:

```bash
flutter clean
```

Include the complete Flutter project and required dependencies/configuration files, including `pubspec.yaml` and `pubspec.lock`.

Do not include unnecessary generated directories such as:

- `build/`
- `.dart_tool/`
- `.git/`
- Unnecessary IDE-specific folders.

The extracted submission should be checked on another computer or clean development environment to confirm that its files open correctly and that the application can be built using the instructions provided in this README.

## Generative AI acknowledgement

In accordance with the CSCI 3101U – Mobile Devices course guidelines, our group acknowledges the use of generative AI tools during selected stages of the TravelBuddy application's development.

AI tools were used to support programming, understanding Flutter concepts, troubleshooting, testing, and documentation where applicable.

Each group member is responsible for understanding, reviewing, testing, maintaining and explaining their contributions.

The following individual acknowledgements preserve the disclosures recorded during earlier project development. References to Live Activity Status and the original ratings and reviews system describe functionality developed during earlier stages of the project.

### 1. Brandon D'sa — 100926532

**AI Tool Used:** ChatGPT 5.6 Sol (Codex) - Medium

**Areas of Contribution:** Trip Planner, Trip/Favourite Notifications, and Live Activity Status.

#### Purpose of AI Use

I used ChatGPT as a learning and development resource to better understand Flutter and Dart concepts relevant to my assigned features. This included learning how Flutter widgets handle user interactions, how application data can be managed, and how Android notifications are configured.

AI also provided assistance with selected implementation details, troubleshooting, and testing. I reviewed and tested the resulting functionality using Android Studio and an Android emulator.

#### AI Prompts — Learning-Focused Examples

*The following are reconstructed examples of learning-focused questions relevant to the development process, not verbatim records of previously submitted prompts.*

**Prompt 1 — Understanding Flutter Date and Time Pickers**

> "Can you explain how Flutter's `showDatePicker()` and `showTimePicker()` methods work in Dart? I want to understand how selected dates and times can be displayed in a mobile application's interface."

**Topic:** Flutter widgets, asynchronous functions, and user input.

**Prompt 2 — Learning Form Validation in Flutter**

> "How does Flutter's `Form` widget work with `TextFormField` and validators? Can you explain how validation messages are displayed when users leave required fields empty or enter invalid information?"

**Topic:** Forms, input validation, and error handling.

**Prompt 3 — Understanding Local Data Storage**

> "Can you explain how the `shared_preferences` package works in Flutter? I'm learning how mobile applications store small amounts of data locally and retrieve that information when the application restarts."

**Topic:** Local persistence, data management, and asynchronous operations.

**Prompt 4 — Learning Android Notification Concepts**

> "What is the difference between local notifications and push notifications in Flutter? Can you show me, via a coding example related to my project as to how notification permissions, notification channels, and scheduled reminders work on Android devices and how to implement it?"

**Topic:** Android notifications, permissions, and scheduling.

**Prompt 5 — Understanding Flutter State Management**

> "Can you show me how `ChangeNotifier`, `setState()`, and stateful widgets work in Flutter? I want to understand how to code the application's interface so it can automatically updates when a status changes, such as switching between Quiet, Moderate, and Busy. Or when I set a reminder for an upcoming event planned for the app"

**Topic:** State management, reactive user interfaces, and status indicators.

**Prompt 6 — Learning How to Implement Multiple Scheduled Trip Reminders**

> "Can you explain how to schedule multiple local notifications for a single upcoming event in Flutter using Dart? For example, if a user plans a visit through my Trip Planner feature, how could I structure reminders to appear 60 or 90 minutes, 30 minutes, and 5 minutes before the event? Please provide a coding example demonstrating how reminder times are calculated and how notifications can be updated or cancelled if the user edits or deletes their planned visit."

**Topic:** Asynchronous programming, local notification scheduling, date/time calculations, notification identifiers, and reminder management.

**Prompt 7 — Understanding Heads-Up Notifications and In-App Reminder Banners**

> "Can you explain the difference between Android heads-up notifications and notification banners displayed directly inside a Flutter application? I'm trying to understand how to make upcoming trip reminders more visible without requiring users to open their notification shade. Can you show me an example using Flutter widgets and Android notification channels, including how a user could tap 'View Trip' to navigate to the corresponding planned visit? Also, how could I display a countdown showing the remaining time before an event?"

**Topic:** Android notification channels, heads-up notifications, Flutter UI overlays, navigation callbacks, and countdown-based user interface updates.

#### Independent Work and Verification

I was responsible for integrating and verifying the Trip Planner, notification functionality, and activity-status components within our group's TravelBuddy application. I reviewed the implementation, tested its functionality using an Android emulator, and worked through issues encountered during development.

Generative AI assisted with understanding technical concepts, selected coding tasks, troubleshooting, and testing. The work was reviewed and tested as part of our group's development process.

---

### 2. Abdul Jawad Syed

**AI Tool(s):** Claude

**Areas of Contribution:** Implemented the "Find Nearby Attractions" feature by integrating the geolocator package for GPS permissions and coordinates, and using the http package to make real API requests to the Wikipedia Geosearch API to fetch and display live location-based data.

**Purpose:** I used AI to generate the service layer code that handles asynchronous HTTP requests and JSON parsing, as well as to troubleshoot emulator-specific network errors (like SSL handshake failures and API timeouts) that prevented the initial OpenStreetMap integration from working.

**Prompt(s):**

> Please write a service class that uses the geolocator package to get the user's current latitude/longitude, and then makes an HTTP GET request to a free public API (like Wikipedia or OpenStreetMap) to fetch nearby points of interest. It should return a list of objects with name, distance, and category.

> My HTTP request to the Overpass API is failing with a 406 error and then a 502 timeout on the Android Emulator. Can you provide a fixed version of the code that handles User-Agent headers correctly, implements a timeout to prevent freezing, and tries multiple API mirrors?

**Contribution and Verification:**

AI Assistance: The AI generated the initial boilerplate for the NearbyAttractionsService class, including the logic for mapping raw JSON API responses to my Dart NearbyAttraction model. It also provided the specific HTTP headers required to bypass emulator security restrictions.

Verification: I independently set up the Android Manifest permissions and iOS Info.plist configurations required for GPS access. I verified the functionality by manually setting the emulator's GPS coordinates to Oshawa (43.8971, -78.8658) via Extended Controls and confirming that the app successfully fetched real-world landmarks like the "Robert McLaughlin Gallery" and "Oshawa Museum" rather than returning mock data. I also reviewed the code to ensure error handling (try/catch blocks) was robust enough to display user-friendly messages if the API went offline.

---

### 3. Daniel Grgic

**AI Tool(s):** Claude (Anthropic)

**Areas of Contribution:** Reviews and ratings, HTTP requests for attraction details and opening hours, aggregated ratings and review lists.

**Purpose:** I used Claude to find free, key-less public APIs that I used to provide attraction details and opening hours, and to understand how to connect them to our app. This includes how to send the HTTP requests, what each API returns, how to follow the services' usage rules, and how to turn the returned data into something the app can display.

**Prompt(s):**

*Unfortunately I deleted the conversation because I didn't think that I'd need to remember any of the prompts word for word, so the following is more or less a guess based on what I remember needing it for:*

> "What free APIs are there that don't need an API key or billing that I could use in a Flutter app to get details about tourist attractions like address, phone number, website and opening hours?"

> "How do I use OpenStreetMap Nominatim from Flutter to search for a place by name and get its opening hours? What do the extratags and addressdetails parameters do, and what are the rules I need to follow if any?"

> "How can I use the Wikipedia REST API to get a short description and image for an attraction, and how do I avoid showing the wrong article when the name matches a different place?"

> "OpenStreetMap gives opening hours as a string like Mo-Fr 09:00-17:00; Sa 10:00-16:00; Su off. How can I parse that in Dart into a weekly schedule and work out whether a place is open right now?"

> "How do I handle timeouts, failed requests and missing data from these APIs in Flutter, so the app shows a loading state, a retry option, and fallback information instead of crashing?"

**Contribution and Verification:**

AI assistance was used for the AttractionDetailsService (Nominatim and Wikipedia requests), the opening-hours parser, and the error handling in AttractionInfoSection. I used the suggested code in the attraction details sheet and connected it to the rest of the app. I tested it on an Android emulator using real Oshawa and Toronto attractions, checking that hours, addresses and descriptions loaded correctly, that the Open now and Closed now status matched the listed hours, and that turning off the network showed the Retry button and fallback hours.

---

### 4. Ebaadurrub Awan

**AI Tool(s):** ChatGPT 5.6 Sol (Codex) - Medium

**Purpose:** Local storage, offline support, snackbars, Recently Viewed attractions, private visit notes, and Trip Planner improvements.

**Prompt(s):**

> "I would like to know how I may store a list of preferred tourist attractions using Flutter's shared_preferences. I am looking for help with understanding how to add the list to preferences once a user clicks a favorite button and then retrieve that list upon restarting the application."

> "How do I cache the detailed information about attractions (address, open times, description, url of picture) received through api in Flutter? Can you please describe in detail how I can cache this data locally so that my application will be able to display this data even though there is no connection to the Internet?"

> "What does cached_network_image do in Flutter? I'd love some clarification on how it can load an image from a URL, store it on your device, and display a spinner/fallback image if it can't load?"

> "Can you please provide me with guidance on how to display a snackbar in Flutter whenever a user adds/removes an attraction from their favorites? The goal here is to have the app display something very quick and informative, e.g., 'Added to Favorites', 'Removed from Favorites'."

> "How can I use SQLite with Flutter to save the three most recently viewed attractions? I want to record an attraction whenever its details page is opened, keep only the latest three items, and display them in a Recently Viewed section after the app restarts."

> "I want reviews to be private visit notes rather than public API reviews. How can I let a user add a personal rating, written memory, and optional photos after completing a planned visit, then store and display those notes only on their device?"

> "How can I improve my Flutter trip planner budget feature so it uses real planned costs instead of an estimated fixed amount per attraction? I need each visit to optionally include a cost, and the budget card should show the budget, planned total, and remaining or over-budget amount."

> "How can I add a completed state to a planned Flutter trip? When the user marks a visit as completed, I want it moved from upcoming visits to past visits, its notification cancelled, and an option shown to add a private visit note."

> "Can you to clean up the code base by splitting the large main.dart file into separate Flutter files for screens, widgets, services, models, and features. I wanted the project to be easier to read, maintain, and work on as a group."

**Contribution and Verification:**

I utilized AI to assist in implementing offline caching for attraction information and image data, snack bars for user feedback, and local favourite storage. I reviewed my own code to integrate these features into the completed app and verified that they worked properly with the app’s navigation and attraction display screens. I also used AI to help organize the codebase by separating large files into smaller screens, widgets, and service files. In addition, I changed the example attractions area into a Recently Viewed section, removed the unfinished live crowd/activity feature, and changed public reviews into private visit notes stored on the user’s device. I improved the Trip Planner by allowing users to add favourites as destinations, mark visits as completed, add planned costs, and track their trip budget.

---

### 5. Levent Cakir

**AI Tool(s):** Claude

**Purpose:** UI Help and Assistance.

**Prompt(s):**

> "Fill in a list of sample destinations according to the mockup images provided, write and include attributes like name, location, rating, distance, description and the imageurl for the thumbnail image."

> "SizedBox(...) (Code Section) is giving me this error (Image File) I am unfamiliar with. Please explain the issue and provide a solution."

> "Write helper functions to format date and time each according to the following (Code Section)"

**Contribution and Verification:**

AI was mainly used to fill in for tasks I found more tedious like creating the initial templates for the locations in the base UI before other features were implemented by others. More prompts were used for general knowledge and research to learn about dart and more UI elements but those prompts were lost and in large numbers. AI was also helpful in error solving and explaining error messages I could not decipher.

---

### 6. Final project documentation

**AI Tool Used:** ChatGPT (GPT-6.2).

**Purpose:** Source-code investigation, comparison of application versions, organization of development evidence, and updating the existing project README for the final submission.

**Prompt excerpts:**

> "I want you to discover those undocumented changes through actual source code inspection."

> "Use November_9_README.md as the foundation and preserve its existing [...] Markdown formatting [...] Section hierarchy and headings [...] Table of contents [...] Professional writing style."

> "Also keep in mind the requirement's needed for the ReadMe.md via the part 3 final submission guide I uploaded as well."

AI assistance was used to examine the supplied final application source, Git comparison, changed-file report, commit history, original README and Part 3 Final Submission Guide.

This assistance was used to identify implemented functionality, update technical documentation, preserve historical contributions, distinguish discontinued functionality from active functionality, and align the README with the final submission requirements.

No application source code was changed as part of this documentation task.

### Academic Integrity Statement

All generative AI assistance is acknowledged in accordance with the course's academic integrity requirements. Group members remain responsible for understanding, verifying, debugging, and maintaining their submitted contributions.

*Final confirmation: Each contributor has verified in the existing disclosure and added any subsequent AI usage or state that no additional AI was used. Reconstructed prompts remain identified as such;*

---

**TravelBuddy**

CSCI 3101U — Mobile Devices  
Ontario Tech University  
Fall 2026 — Final Project Submission

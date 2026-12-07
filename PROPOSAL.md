# ReadTrack project proposal

**Target user.** Readers who want to find books and track their own reading.

**Product.** Discover titles and authors, keep a personal library, and review progress toward an annual reading goal.

**Screens.** Sign in, Discover, Book Details, My Library, Library Entry Form, Statistics, Settings, and About.

**Data.** Open Library provides search results and work details. A dedicated MockAPI project stores the reading status, page counts, ratings, and reviews. The principal models are Book, Author, LibraryEntry, UserSession, AppSettings, and ReadingStatistics.

**Storage and device feature.** Secure storage restores the demo session. Shared preferences hold settings. An Android document cache keeps recent catalogue pages available offline. The Android camera or system photo picker supplies a profile picture.

**Ownership.** See [TEAM.md](TEAM.md) for the course ownership table and contributions.

**Risks.** Network loss is covered by the catalogue cache and offline demo. MockAPI access requires a project URL. Real credentials and personal data stay out of the public demonstration backend. The release build requires a user keystore.

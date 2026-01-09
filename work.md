
*** Task Overview
For this project, I have developed a Flutter Job Application Tracker application that allows users to manage their job applications. Users are able to sort applications based on status (Applied, Interviewing, Offer, Accepted, Rejected) and also display job deadlines coming up on a calendar. The application is developed using GetX as its state management solution and GetStorage for data storage.

***Easy Parts
1.UI Screens : The most enjoyable part of the assignment was creating the screens. This was accomplished through the use of Flutter widgets such as ListView, Card, and TableCalendar.

2.GetX Integration : Setting up the controllers and reactive state management with GetX was simple once the pattern was clear. It made updating the UI whenever the data changed very smooth.

3.Local Storage : Storing the jobs through GetStorage as JSON was quite easy and efficient. This helped the app recall every job even after closing it.

4.Theme Switching : Implementing light/dark mode was clean with GetX. Users can toggle the theme, and their preference is saved automatically

*** Challenging Parts

1.Swipe to Edit/Delete : Using Dismissible to allow swipe gestures was tricky. I had to carefully handle the logic to edit when swiping right and delete when swiping left without breaking the UI or accidentally deleting the wrong item.

2.Calendar State Management : Managing the selectedDay and focusedDay separately in the calendar took some planning. Ensuring the correct day is highlighted and tasks are displayed properly was a bit tricky.

3.Calendar Display: Although the table_calendar package did most of the heavy lifting, integrating it with dynamic job data and handling events required extra effort to make it feel smooth and responsive.

*** Extra Features (Bonus)
1.Search Bar : Users can search for jobs by company name or position, making it easy to quickly find what they need.

2.Dark/Light Mode : Users can switch between themes.

3.Swipe Actions :Implemented swipe gestures for editing (right swipe) and deleting (left swipe), making the app feel more easy and interactive.

4.Job Details Page :Clicking on a job opens a detail page where users can see all the information about that job.

5.Swipe Up on Calendar:Implemented a custom draggable sheet on the calendar tab that users can swipe up to expand the job list 

6.Status Filter Chip:Added filter chips in the app bar (All, Applied, Interviewing, Offer, Accepted, Rejected) so users can quickly filter jobs by status.

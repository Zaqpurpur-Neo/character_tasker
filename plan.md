# Planning Side

the feature list for now that crossed my mind:
- crud the item
- search feature
- the item has image and category as i explain bellow
- i dont want target date because for me i try it didnt work and i keep expanding the deadline so just timer
- make it multiple pages (pages feature not thinked yet)
- the item stored all in hive ce local storage
- category has categorytype and can be createa as i exlpain bellow
- i card on top what am i current worked, if not just card that indicatae now currently workingon anything
- i can only worked one item and a time, and can only change if im cancel or done with it
- maybe add some timer with days/hour/minute and compare with current time so its not running on background from when i start or change into progress
- so the item has some sort start project or start art and there is popup dialog show to confirm start the porject
- i can click the item on the list on main and i can also click the card on the main on top
- the list page is (for now) [use bottom navigation]:
  - home page / main page (visible on nav) -> contains card on top and the bottom is the list of item (maybe 5 or 10 and button of see more into full page list)
  - full list character page (visible on nav) -> contains full list of the items and also the search and the filter. the filter contains by category, date, and category type, and also add floating action button into create new item page, we can start or edit or delete, edit and delete i want to hide on the triple dot on somethings like that, has floating action button into character create page (similiar to category create page etc)
  - character item page (not visible on nav) -> contains image of the character, category, etc necessary for teh chracter, it has edit icon and delete icon and also start button (cant be clicked if other character is already started)
  - create new item page (not visible on nav) -> create new character list item, i need to make the id string or make something feature to make sure the character is not duplicated, can create description or note, add new image is must thing todo because the character need to be exist, if it original character, the user need to add image themself 
  - list category page (visible on nav) -> list of the category of the character, it can be clicked and search and filter by category type, for example category genshin can be clicked, it has banner and image icon like twitter page some sort of that, and when we clicked, it open category item page
  - category item page (not visible on nav) -> contains ui like on twitter profile has banner and image, and on the bottom list of all character on that currrent category that we added, yes the character item can also be clicked, it contains edit and delete icon and etc
  - category type page (visible on nav) -> simple like todo app list added has floating action button search etc
  - history page ((visible on nav)) ->  contains history of what character or category you created, edit and delete, also contains history of what i started, what i done, what i undone, and what i canceled. this two history is two different section and like youtube i can click view more to see on seperated page the corresponede on each topic
- for now that is the current page crosed on my mind, the page like create and edit you can think of like classic crud system

this is for my first tought. maybe this is the struct or model that maybe i want to implement

Category and Category Type that dynamic but has default value
Character and CharacterState model, not full feature yet
```dart
typedef CategoryType = String;

class Category {
  final String id;
  final String name;
  final CategoryType categoryType;
  final String? imagePath;
  final String? bannerImagePath;

  const Category({
    required this.id,
    required this.name,
    required this.categoryType,
    this.imagePath,
    this.bannerImagePath,
  });
}

final List<CategoryType> categoryTypeList = [
  "Games",
  "V-Tuber",
  "Original Character",
  "Anime",
];

enum CharacterState { todo, progress, done }

class CharacterEntry {
  final String id;
  final String name;
  final Category category;
  final String imagePath;
  final CharacterState characterState;
  final String descriptions;

  const CharacterEntry({
    required this.id,
    required this.name,
    required this.category,
    required this.imagePath,
    this.characterState = CharacterState.todo,
    this.description = "",
  });
}
```

lib/
  main.dart                                   (P1) open Hive, seed defaults, runApp

  app/
    app.dart                                  (P1) MaterialApp.router + theme
    router.dart                               (P1) go_router with 4 tabs
    theme.dart                                (P1) colors, text styles

  data/
    hive_adapters.dart                        (P1) @GenerateAdapters list
    hive_adapters.g.dart                      generated, do not edit
    hive_setup.dart                           (P1) open boxes, seed default types

    models/
      category_type.dart                      (P1)
      category.dart                           (P1)
      character.dart                          (P1) includes CharacterState enum
      history_event.dart                      (P4) includes HistoryType, TargetKind

    repositories/
      category_type_repository.dart           (P1)
      category_repository.dart                (P1)
      character_repository.dart               (P1, start/cancel/done logic added in P2)
      history_repository.dart                 (P4)
      settings_repository.dart                (P2) activeCharacterId

    services/
      image_service.dart                      (P1) pick, copy, delete image files

  features/
    shell/
      main_shell.dart                         (P1) scaffold with bottom nav

    home/
      home_page.dart                          (P1) list of latest characters
      widgets/
        current_work_card.dart                (P2) the "currently working" card

    characters/
      character_list_page.dart                (P1) full list
      character_detail_page.dart              (P1)
      character_form_page.dart                (P1) create and edit in one page
      widgets/
        character_card.dart                   (P1) one item in the list
        character_filter_sheet.dart           (P3) bottom sheet for filters

    categories/
      category_list_page.dart                 (P1)
      category_detail_page.dart               (P1, Twitter style look in P5)
      category_form_page.dart                 (P1) create and edit in one page
      widgets/
        category_card.dart                    (P1)

    category_types/
      category_type_page.dart                 (P1) simple list with add dialog

    history/
      history_page.dart                       (P4) two sections
      history_changes_page.dart               (P4) "view more" for changes
      history_work_page.dart                  (P4) "view more" for work
      widgets/
        history_tile.dart                     (P4)

  shared/
    widgets/
      confirm_dialog.dart                     (P1) reused for delete, start, cancel
      empty_state.dart                        (P1) "nothing here yet" message
      image_picker_field.dart                 (P1) tap to choose image, shows preview
      timer_text.dart                         (P2) shows live elapsed time
    utils/
      format_duration.dart                    (P2) seconds into "2d 3h 15m"
      normalize_name.dart                     (P1) trim + lowercase for duplicate check

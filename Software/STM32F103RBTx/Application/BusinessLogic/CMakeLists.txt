add_library(BusinessLogic OBJECT)

target_sources(BusinessLogic
    PUBLIC 
        FILE_SET CXX_MODULES 
        BASE_DIRS "${CMAKE_CURRENT_SOURCE_DIR}/Modules"
        FILES
            Modules/TickableConcept.cppm
            Modules/TickDelegate.cppm
            Modules/SlotTableScheduler.cppm
            Modules/TaskId.cppm

            Modules/EveryNCalls.cppm
            
            Modules/MeasurementSubsystem.cppm
            Modules/UserInterfaceSubsystem.cppm

            Modules/ApplicationComponent.cppm
            Modules/ApplicationFacade.cppm
            Modules/MeasurementCoordinator.cppm
)

target_sources(BusinessLogic 
    PRIVATE
        Src/ApplicationFacade.cpp
        Src/MeasurementSubsystem.cpp
        Src/UserInterfaceSubsystem.cpp
        Src/MeasurementCoordinator.cpp
)

target_link_libraries(BusinessLogic PUBLIC # todo PUBLIC for unit tests, but should be PRIVATE
    Device
    Driver
)

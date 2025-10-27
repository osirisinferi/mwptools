# mwp Follow Me

## Description

May 2023, {{ mwp }} supports an implementation of INAV's [Follow Me](https://github.com/iNavFlight/inav/wiki/INAV-Remote-Management,-Control-and-Telemetry#follow-me-gcs-nav).

In order to use this:

* There must be an active MSP link with the vehicle
* The vehicle must be armed
* The vehicle must be in `POSHOLD` with the `GCS NAV` mode also asserted.

In addition to the manual (drag icon) positioning described below, it is also possible to use a local `gpsd` instance to drive the follow me location by checking the GPSd box.

![Unarmed followme](images/mwp-follow-me4.avif)

!!! note "Legacy Images"
    The remaining images this section are from legacy mwp, however the capability is the same.

Under the **Edit** menu, there is a new option **Set FollowMe Point**. Until you're armed and in POSHOLD this is not sensitive.
![Unarmed followme](images/follow_me_1.avif)

Now armed, but not POSHOLD (orange Home icon showing), still not sensitive ...
![Armed followme](images/follow_me_2.avif)

Now in POSHOLD. note the green POSHOLD icon ... menu option is sensitive!
![PH_followme](images/follow_me_3.avif)

Clicking the menu option invokes the FollowMe dialog:
![followme_dialog](images/follow_me_4.avif)

The FollowMe desired location is indicated by the  *second* green icon (with the **⨁** symbol). This may be dragged to the required location. An altitude, relative to home may also be set, `0` means don't change altitude.

Once mwp has transmitted the desired location (WP#255), mwp will interrogate the FC for confirmation (WP#254, sic). This is logged, for example:

    11:31:38.530919 Special WP#254 (4) 35.772714 140.361790 20m 0°

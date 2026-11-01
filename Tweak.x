#define UNRESTRICTED_AVAILABILITY
#import <PSHeader/CameraApp/CAMCaptureCapabilities.h>

%hook CAMCaptureCapabilities

- (BOOL)isSupportedVideoConfiguration:(NSInteger)videoConfiguration forMode:(NSInteger)mode device:(NSInteger)device {
    // Slo-mo-only HFR: 720p120, 720p240, 1080p120, 1080p240, 4k120, 4k100.
    if (mode == 1) {
        switch (videoConfiguration) {
            case 2:
            case 3:
            case 4:
            case 8:
            case 13:
            case 14:
                return %orig(videoConfiguration, 2, device);
        }
    }
    return %orig;
}

%end

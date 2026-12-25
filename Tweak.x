#define UNRESTRICTED_AVAILABILITY
#import <CoreText/CoreText.h>
#import <PSHeader/CameraApp/CAMCaptureCapabilities.h>
#import <version.h>

%hook CAMCaptureCapabilities

- (BOOL)isSupportedVideoConfiguration:(NSInteger)videoConfiguration forMode:(NSInteger)mode device:(NSInteger)device {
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

static BOOL VHFRIsWideFormatChip(NSString *text) {
    return text.length >= 3;
}

%group FormatSheetOverflow

%hookf(CTLineRef, CTLineCreateWithAttributedString, CFAttributedStringRef attr) {
    NSString *text = attr ? [(__bridge NSAttributedString *)attr string] : nil;
    if (!VHFRIsWideFormatChip(text))
        return %orig;
    NSMutableAttributedString *fitted = [(__bridge NSAttributedString *)attr mutableCopy];
    NSRange all = NSMakeRange(0, fitted.length);
    CGFloat kern = -1.15;
    [fitted addAttribute:(NSString *)kCTKernAttributeName value:@(kern) range:all];
    if ([text isEqualToString:@"720P"]) {
        CTFontRef font = (__bridge CTFontRef)[fitted attribute:(NSString *)kCTFontAttributeName atIndex:0 effectiveRange:NULL];
        if (font) {
            CTFontRef smaller = CTFontCreateCopyWithAttributes(font, CTFontGetSize(font) * 0.85, NULL, NULL);
            [fitted addAttribute:(NSString *)kCTFontAttributeName value:(__bridge id)smaller range:all];
            CFRelease(smaller);
        }
    }
    return %orig((__bridge CFAttributedStringRef)fitted);
}

%end

%ctor {
    %init;
    if (IS_IOS_OR_NEWER(iOS_26_0))
        %init(FormatSheetOverflow);
}

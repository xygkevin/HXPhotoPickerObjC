//
//  HXPhotoDefine.h
//  HXPhotoPickerExample
//
//  Created by Silence on 2017/11/24.
//  Copyright © 2017年 Silence. All rights reserved.
//

#ifndef HXPhotoDefine_h
#define HXPhotoDefine_h

#import <UIKit/UIKit.h>
#import <CommonCrypto/CommonDigest.h>
#import "NSBundle+HXPhotoPicker.h"

/// 当前版本
#define HXVersion @"3.3.2"

// 日志输出
#ifdef DEBUG
#define NSSLog(FORMAT, ...) fprintf(stderr,"%s:%d\t%s\n",[[[NSString stringWithUTF8String:__FILE__] lastPathComponent] UTF8String], __LINE__, [[NSString stringWithFormat:FORMAT, ##__VA_ARGS__] UTF8String]);
#else
#define NSSLog(...)
#endif

/// 如果想要HXPhotoView的item大小自定义设置，请修改为 1
/// 如果为pod导入的话，请使用  pod 'HXPhotoPicker/CustomItem'
/// 并且实现HXPhotoView的代理
/// - (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath isAddItem:(BOOL)isAddItem photoView:(HXPhotoView *)photoView
/// 如果不实现此代理，item的小大将默认 (100, 100)
#define HXPhotoViewCustomItemSize 0

#define HXRound(x) (round(x*100000)/100000)
#define HXRoundHundreds(x) (round(x*100)/100)
#define HXRoundDecade(x) (round(x*10)/10)

#define HXRoundFrame(rect) CGRectMake(HXRound(rect.origin.x), HXRound(rect.origin.y), HXRound(rect.size.width), HXRound(rect.size.height))
#define HXRoundFrameHundreds(rect) CGRectMake(HXRoundHundreds(rect.origin.x), HXRoundHundreds(rect.origin.y), HXRoundHundreds(rect.size.width), HXRoundHundreds(rect.size.height))

#define HXEncodeKey @"HXModelArray"

#define HXCameraImageKey @"HXCameraImageURLKey"

#define HXPhotoPickerLibraryCaches [NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES) lastObject]

#define HXPhotoPickerDocuments [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) firstObject]

//#define HXPhotoPickerLocalModelsPath [HXPhotoPickerDocuments stringByAppendingPathComponent:[NSString stringWithFormat:@"%@/localModels", HXPhotoHeaderSearchPath]]

#define HXPhotoPickerLocalModelsPath [HXPhotoPickerLibraryCaches stringByAppendingPathComponent:@"localModels"]

#define HXPhotoHeaderSearchPath @"com.silence.hxphotopicker"

#define HXPhotoPickerAssetCachesPath [HXPhotoPickerLibraryCaches stringByAppendingPathComponent:HXPhotoHeaderSearchPath]

#define HXPhotoPickerCachesDownloadPath [HXPhotoPickerAssetCachesPath stringByAppendingPathComponent:@"download"]

#define HXPhotoPickerDownloadVideosPath [HXPhotoPickerCachesDownloadPath stringByAppendingPathComponent:@"videos"]

#define HXPhotoPickerDownloadPhotosPath [HXPhotoPickerCachesDownloadPath stringByAppendingPathComponent:@"photos"]

#define HXPhotoPickerCachesLivePhotoPath [HXPhotoPickerAssetCachesPath stringByAppendingPathComponent:@"LivePhoto"]

#define HXPhotoPickerLivePhotoVideosPath [HXPhotoPickerCachesLivePhotoPath stringByAppendingPathComponent:@"videos"]

#define HXPhotoPickerLivePhotoImagesPath [HXPhotoPickerCachesLivePhotoPath stringByAppendingPathComponent:@"images"]

#define HXShowLog NO

#define HX_UI_IS_IPAD ([UIDevice currentDevice].userInterfaceIdiom == UIUserInterfaceIdiomPad)//(UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad)

#define HX_ALLOW_LOCATION ([[NSBundle mainBundle] objectForInfoDictionaryKey:@"NSLocationWhenInUseUsageDescription"] || [[NSBundle mainBundle] objectForInfoDictionaryKey:@"NSLocationAlwaysUsageDescription"])

#define HX_PREFERS_STATUS_BAR_HIDDEN [[[NSBundle mainBundle] objectForInfoDictionaryKey:@"UIViewControllerBasedStatusBarAppearance"] boolValue]

#define HasAFNetworking (__has_include(<AFNetworking/AFNetworking.h>) || __has_include("AFNetworking.h"))

#define HasYYWebImage (__has_include(<YYWebImage/YYWebImage.h>) || __has_include("YYWebImage.h"))

#define HasYYKit (__has_include(<YYKit/YYKit.h>) || __has_include("YYKit.h"))

#define HasYYKitOrWebImage (__has_include(<YYWebImage/YYWebImage.h>) || __has_include("YYWebImage.h") || __has_include(<YYKit/YYKit.h>) || __has_include("YYKit.h"))

#define HasSDWebImage (__has_include(<SDWebImage/UIImageView+WebCache.h>) || __has_include("UIImageView+WebCache.h"))

static inline UIWindow * _Nullable HXCurrentKeyWindow(void) {
    UIWindowScene *fallbackScene = nil;
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (![scene isKindOfClass:[UIWindowScene class]]) {
            continue;
        }
        UIWindowScene *windowScene = (UIWindowScene *)scene;
        if (windowScene.activationState == UISceneActivationStateForegroundActive) {
            return windowScene.keyWindow ?: windowScene.windows.firstObject;
        }
        if (fallbackScene == nil && windowScene.activationState == UISceneActivationStateForegroundInactive) {
            fallbackScene = windowScene;
        }
    }
    return fallbackScene.keyWindow ?: fallbackScene.windows.firstObject;
}

static inline UIEdgeInsets HXCurrentSafeAreaInsets(void) {
    UIWindow *window = HXCurrentKeyWindow();
    return window ? window.safeAreaInsets : UIEdgeInsetsZero;
}

/// 当前窗口的点尺寸。窗口还没创建时使用前台 WindowScene 的屏幕尺寸。
static inline CGSize HXCurrentScreenSize(void) {
    UIWindow *window = HXCurrentKeyWindow();
    if (window) {
        CGSize size = window.bounds.size;
        if (size.width > 1.0 && size.height > 1.0) {
            return size;
        }
    }
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (![scene isKindOfClass:[UIWindowScene class]]) {
            continue;
        }
        CGSize size = ((UIWindowScene *)scene).screen.bounds.size;
        if (size.width > 1.0 && size.height > 1.0) {
            return size;
        }
    }
    return CGSizeZero;
}

/// 手机是否有刘海、灵动岛或 Home 指示条。iPad 的安全区不按这套手机边距处理。
static inline BOOL HXPhoneHasSafeArea(void) {
    if (HX_UI_IS_IPAD) {
        return NO;
    }
    UIEdgeInsets insets = HXCurrentSafeAreaInsets();
    return insets.top > 20.0 || insets.bottom > 0.0 || insets.left > 0.0 || insets.right > 0.0;
}

static inline CGFloat HXScreenScale(void) {
    UIWindow *window = HXCurrentKeyWindow();
    CGFloat scale = window.windowScene.screen.scale;
    if (scale > 0) {
        return scale;
    }
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (![scene isKindOfClass:[UIWindowScene class]]) {
            continue;
        }
        scale = ((UIWindowScene *)scene).screen.scale;
        if (scale > 0) {
            return scale;
        }
    }
    return 1;
}

static inline CGRect HXCurrentScreenBounds(void) {
    return (CGRect){CGPointZero, HXCurrentScreenSize()};
}

static inline UIImage * _Nullable HXGraphicsImage(CGSize size, CGFloat scale, BOOL opaque, void (^ _Nullable actions)(CGContextRef _Nonnull context)) {
    if (size.width < 1 || size.height < 1) {
        return nil;
    }
    UIGraphicsImageRendererFormat *format = [UIGraphicsImageRendererFormat preferredFormat];
    format.opaque = opaque;
    if (scale > 0) {
        format.scale = scale;
    }
    UIGraphicsImageRenderer *renderer = [[UIGraphicsImageRenderer alloc] initWithSize:size format:format];
    return [renderer imageWithActions:^(UIGraphicsImageRendererContext *rendererContext) {
        if (actions) {
            actions(rendererContext.CGContext);
        }
    }];
}

#define HX_ScreenWidth HXCurrentScreenSize().width
#define HX_ScreenHeight HXCurrentScreenSize().height

/// 兼容旧名字：表示手机有顶部或底部安全区，不再按机型分辨率判断。
#define HX_IS_IPhoneX_All HXPhoneHasSafeArea()
#define HX_IS_IPHONEX HXPhoneHasSafeArea()

/// 状态栏区域高度。状态栏隐藏时仍保留刘海、灵动岛对应的顶部安全区。
static inline CGFloat HXStatusBarHeightValue(void) {
    UIWindow *window = HXCurrentKeyWindow();
    CGFloat safeTop = window.safeAreaInsets.top;
    CGFloat statusBarHeight = window.windowScene.statusBarManager.statusBarFrame.size.height;
    return MAX(safeTop, statusBarHeight);
}

static inline UINavigationController * _Nullable HXFrontNavigationController(UIViewController * _Nullable vc, NSMutableSet * _Nonnull visited) {
    if (vc == nil || [visited containsObject:vc]) {
        return nil;
    }
    [visited addObject:vc];
    UINavigationController *presentedNav = HXFrontNavigationController(vc.presentedViewController, visited);
    if (presentedNav) {
        return presentedNav;
    }
    if ([vc isKindOfClass:[UITabBarController class]]) {
        UINavigationController *nav = HXFrontNavigationController(((UITabBarController *)vc).selectedViewController, visited);
        if (nav) {
            return nav;
        }
    }
    if ([vc isKindOfClass:[UINavigationController class]]) {
        UINavigationController *nav = (UINavigationController *)vc;
        if (nav.visibleViewController && nav.visibleViewController != nav) {
            UINavigationController *innerNav = HXFrontNavigationController(nav.visibleViewController, visited);
            if (innerNav) {
                return innerNav;
            }
        }
        return nav;
    }
    return vc.navigationController;
}

static inline BOOL HXNavigationBarIsVisible(UINavigationController * _Nullable nav) {
    UINavigationBar *bar = nav.navigationBar;
    if (nav == nil || bar == nil || nav.navigationBarHidden || bar.hidden || bar.alpha < 0.01 || bar.window == nil) {
        return NO;
    }
    Class customBarClass = NSClassFromString(@"HXPhotoCustomNavigationBar");
    if ([bar isKindOfClass:customBarClass]) {
        return NO;
    }
    return YES;
}

static inline CGFloat HXMeasuredNavigationBarContentHeight(UIWindow * _Nullable window) {
    CGFloat width = CGRectGetWidth(window.bounds);
    if (width < 1) {
        width = HXCurrentScreenSize().width;
    }
    static BOOL measuring = NO;
    if (measuring || window == nil) {
        return HX_UI_IS_IPAD ? 50.f : 44.f;
    }
    measuring = YES;
    UINavigationBar *bar = [[UINavigationBar alloc] initWithFrame:CGRectMake(0, -1000, width, 0)];
    bar.alpha = 0;
    bar.userInteractionEnabled = NO;
    [window addSubview:bar];
    [bar sizeToFit];
    CGFloat height = CGRectGetHeight(bar.bounds);
    if (height <= 1 || height > 80) {
        height = [bar sizeThatFits:CGSizeMake(width, CGFLOAT_MAX)].height;
    }
    [bar removeFromSuperview];
    measuring = NO;
    if (height > 1 && height <= 80) {
        return height;
    }
    return HX_UI_IS_IPAD ? 50.f : 44.f;
}

/// 当前界面导航栏本身的高度，不包含状态栏。导航栏被隐藏时不读取它的 frame。
static inline CGFloat HXNavigationBarContentHeight(void) {
    UIWindow *window = HXCurrentKeyWindow();
    UINavigationController *nav = HXFrontNavigationController(window.rootViewController, [NSMutableSet set]);
    if (HXNavigationBarIsVisible(nav)) {
        UINavigationBar *bar = nav.navigationBar;
        CGRect frame = [bar convertRect:bar.bounds toView:window];
        if (CGRectIntersectsRect(frame, window.bounds)) {
            CGFloat safeTop = window.safeAreaInsets.top;
            CGFloat overlap = 0;
            if (CGRectGetMinY(frame) < safeTop) {
                overlap = MIN(CGRectGetHeight(frame), safeTop - CGRectGetMinY(frame));
            }
            CGFloat contentHeight = CGRectGetHeight(frame) - overlap;
            if (contentHeight > 1 && contentHeight <= 80) {
                return contentHeight;
            }
        }
    }
    return HXMeasuredNavigationBarContentHeight(window);
}

/// 导航栏加状态栏的高度。
static inline CGFloat HXNavigationBarHeightValue(void) {
    CGFloat contentHeight = HXNavigationBarContentHeight();
    CGFloat barHeight = HXStatusBarHeightValue();
    return contentHeight + barHeight;
}

/// 竖屏为顶部安全区，横屏为左右安全区中较大的一侧，用来避开刘海和灵动岛。
static inline CGFloat HXTopMarginValue(void) {
    UIEdgeInsets insets = HXCurrentSafeAreaInsets();
    UIInterfaceOrientation orientation = HXCurrentKeyWindow().windowScene.interfaceOrientation;
    if (orientation == UIInterfaceOrientationLandscapeLeft || orientation == UIInterfaceOrientationLandscapeRight) {
        return MAX(insets.left, insets.right);
    }
    return insets.top;
}

/// 底部安全区高度，横屏时为 Home 指示条的实际高度。
static inline CGFloat HXBottomMarginValue(void) {
    return HXCurrentSafeAreaInsets().bottom;
}

#define hxNavigationBarHeight HXNavigationBarHeightValue()
#define hxTopMargin HXTopMarginValue()
#define hxBottomMargin HXBottomMarginValue()
#define HXStatusBarHeight HXStatusBarHeightValue()

// 弱引用
#define HXWeakSelf __weak typeof(self) weakSelf = self;
// 强引用
#define HXStrongSelf __strong typeof(weakSelf) strongSelf = weakSelf;

#pragma mark - Hash

#define HX_MAX_FILE_EXTENSION_LENGTH (NAME_MAX - CC_SHA256_DIGEST_LENGTH * 2 - 1)

static inline NSString * _Nonnull HXDiskCacheFileNameForKey(NSString * _Nullable key, BOOL addExt) {
    const char *str = key.UTF8String;
    if (str == NULL) {
        str = "";
    }
    unsigned char digest[CC_SHA256_DIGEST_LENGTH];
    CC_SHA256(str, (CC_LONG)strlen(str), digest);
    NSURL *keyURL = [NSURL URLWithString:key];
    NSString *ext = keyURL ? keyURL.pathExtension : key.pathExtension;
    // File system has file name length limit, we need to check if ext is too long, we don't add it to the filename
    if (ext.length > HX_MAX_FILE_EXTENSION_LENGTH) {
        ext = nil;
    }
    NSMutableString *filename = [NSMutableString stringWithCapacity:CC_SHA256_DIGEST_LENGTH * 2];
    for (int i = 0; i < CC_SHA256_DIGEST_LENGTH; i++) {
        [filename appendFormat:@"%02x", digest[i]];
    }
    if (addExt) {
        filename = [[filename stringByAppendingFormat:@"%@", ext.length == 0 ? @"" : [NSString stringWithFormat:@".%@", ext]] mutableCopy];
    }
    return filename;
}
CG_INLINE UIAlertController * _Nullable hx_showAlert(UIViewController * _Nullable vc,
                                          NSString * _Nullable title,
                                          NSString * _Nullable message,
                                          NSString * _Nullable buttonTitle1,
                                          NSString * _Nullable buttonTitle2,
                                          dispatch_block_t _Nullable buttonTitle1Handler,
                                          dispatch_block_t _Nullable buttonTitle2Handler) {
    UIAlertController *alertController = [UIAlertController alertControllerWithTitle:title
                                                                             message:message
                                                                      preferredStyle:UIAlertControllerStyleAlert];
    
    if ([UIDevice currentDevice].userInterfaceIdiom == UIUserInterfaceIdiomPad) {
        UIPopoverPresentationController *pop = [alertController popoverPresentationController];
        pop.permittedArrowDirections = UIPopoverArrowDirectionAny;
        pop.sourceView = vc.view;
        pop.sourceRect = vc.view.bounds;
    }
    
    if (buttonTitle1) {
        UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:buttonTitle1
                                                               style:UIAlertActionStyleCancel
                                                             handler:^(UIAlertAction * _Nonnull action) {
                                                                 if (buttonTitle1Handler) buttonTitle1Handler();
                                                             }];
        [alertController addAction:cancelAction];
    }
    if (buttonTitle2) {
        UIAlertAction *okAction = [UIAlertAction actionWithTitle:buttonTitle2
                                                           style:UIAlertActionStyleDefault
                                                         handler:^(UIAlertAction * _Nonnull action) {
                                                             if (buttonTitle2Handler) buttonTitle2Handler();
                                                         }];
        [alertController addAction:okAction]; 
    }
    [vc presentViewController:alertController animated:YES completion:nil];
    return alertController;
}


#define HXAlbumCameraRoll @"HXAlbumCameraRoll"
#define HXAlbumPanoramas @"HXAlbumPanoramas"
#define HXAlbumVideos @"HXAlbumVideos"
#define HXAlbumFavorites @"HXAlbumFavorites"
#define HXAlbumTimelapses @"HXAlbumTimelapses"
#define HXAlbumRecentlyAdded @"HXAlbumRecentlyAdded"
#define HXAlbumRecents @"HXAlbumRecents"
#define HXAlbumBursts @"HXAlbumBursts"
#define HXAlbumSlomoVideos @"HXAlbumSlomoVideos"
#define HXAlbumSelfPortraits @"HXAlbumSelfPortraits"
#define HXAlbumScreenshots @"HXAlbumScreenshots"
#define HXAlbumDepthEffect @"HXAlbumDepthEffect"
#define HXAlbumLivePhotos @"HXAlbumLivePhotos"
#define HXAlbumAnimated @"HXAlbumAnimated"

#endif /* HXPhotoDefine_h */

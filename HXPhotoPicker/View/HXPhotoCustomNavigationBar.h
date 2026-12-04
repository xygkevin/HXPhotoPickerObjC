//
//  HXPhotoCustomNavigationBar.h
//  HXPhotoPickerExample
//
//  Created by Silence on 2017/9/22.
//  Copyright © 2017年 Silence. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class HXPhotoConfiguration;

@interface HXPhotoCustomNavigationBar : UIView

@property (nonatomic, strong, readonly) UILabel *titleLabel;
@property (nonatomic, strong, nullable) UIView *titleView;
@property (nonatomic, strong, readonly) UIButton *leftButton;
@property (nonatomic, strong, readonly) UIButton *rightButton;
@property (nonatomic, copy, nullable) NSString *title;
@property (nonatomic, strong, nullable) UIColor *barTintColor;
@property (nonatomic, assign) UIBarStyle barStyle;
@property (nonatomic, assign) BOOL translucent;
@property (nonatomic, assign) BOOL transparentBackground;
@property (nonatomic, strong, nullable) UIImage *backgroundImage;

- (UIButton *)hx_setLeftTitle:(nullable NSString *)title target:(nullable id)target action:(nullable SEL)action;
- (UIButton *)hx_setRightTitle:(nullable NSString *)title target:(nullable id)target action:(nullable SEL)action;
- (UIButton *)hx_setLeftImage:(nullable UIImage *)image target:(nullable id)target action:(nullable SEL)action;
- (UIButton *)hx_setRightImage:(nullable UIImage *)image target:(nullable id)target action:(nullable SEL)action;
- (void)hx_setLeftCustomView:(nullable UIView *)view;
- (void)hx_setRightCustomView:(nullable UIView *)view;
- (void)hx_updateAppearanceWithConfiguration:(nullable HXPhotoConfiguration *)configuration
                                  titleColor:(nullable UIColor *)titleColor
                                   tintColor:(nullable UIColor *)tintColor
                             backgroundColor:(nullable UIColor *)backgroundColor;

@end

@interface UIViewController (HXPhotoCustomNavigationBar)
@property (nonatomic, strong, nullable) HXPhotoCustomNavigationBar *hx_navigationBar;
@end

NS_ASSUME_NONNULL_END

//
//  HXPhotoCustomNavigationBar.m
//  HXPhotoPickerExample
//
//  Created by Silence on 2017/9/22.
//  Copyright © 2017年 Silence. All rights reserved.
//

#import "HXPhotoCustomNavigationBar.h"
#import "HXPhotoConfiguration.h"
#import "HXPhotoDefine.h"
#import "UIView+HXExtension.h"
#import <objc/runtime.h>

@interface HXPhotoCustomNavigationBar ()
@property (nonatomic, strong) UIVisualEffectView *effectView;
@property (nonatomic, strong) UIImageView *backgroundImageView;
@property (nonatomic, strong) UIView *colorView;
@property (nonatomic, strong) UIView *contentView;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UIButton *leftButton;
@property (nonatomic, strong) UIButton *rightButton;
@property (nonatomic, strong) UIView *leftCustomView;
@property (nonatomic, strong) UIView *rightCustomView;
@end

@implementation HXPhotoCustomNavigationBar

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.translucent = YES;
        self.barStyle = UIBarStyleDefault;
        [self addSubview:self.effectView];
        [self addSubview:self.backgroundImageView];
        [self addSubview:self.colorView];
        [self addSubview:self.contentView];
        [self.contentView addSubview:self.titleLabel];
        [self.contentView addSubview:self.leftButton];
        [self.contentView addSubview:self.rightButton];
        [self hx_refreshBackground];
    }
    return self;
}

- (void)setTitle:(NSString *)title {
    _title = [title copy];
    self.titleLabel.text = title;
    self.titleLabel.hidden = self.titleView != nil;
    [self setNeedsLayout];
}

- (void)setTitleView:(UIView *)titleView {
    if (_titleView == titleView) {
        return;
    }
    [_titleView removeFromSuperview];
    _titleView = titleView;
    self.titleLabel.hidden = titleView != nil;
    if (titleView) {
        [self.contentView addSubview:titleView];
    }
    [self setNeedsLayout];
}

- (void)setBarTintColor:(UIColor *)barTintColor {
    _barTintColor = barTintColor;
    [self hx_refreshBackground];
}

- (void)setBarStyle:(UIBarStyle)barStyle {
    _barStyle = barStyle;
    [self hx_refreshBackground];
}

- (void)setTranslucent:(BOOL)translucent {
    _translucent = translucent;
    [self hx_refreshBackground];
}

- (void)setTransparentBackground:(BOOL)transparentBackground {
    _transparentBackground = transparentBackground;
    [self hx_refreshBackground];
}

- (void)setBackgroundImage:(UIImage *)backgroundImage {
    _backgroundImage = backgroundImage;
    self.backgroundImageView.image = backgroundImage;
    [self hx_refreshBackground];
}

- (void)setTintColor:(UIColor *)tintColor {
    [super setTintColor:tintColor];
    [self.leftButton setTitleColor:tintColor forState:UIControlStateNormal];
    [self.rightButton setTitleColor:tintColor forState:UIControlStateNormal];
    self.leftButton.tintColor = tintColor;
    self.rightButton.tintColor = tintColor;
    self.titleLabel.textColor = tintColor;
}

- (UIButton *)hx_setLeftTitle:(NSString *)title target:(id)target action:(SEL)action {
    [self hx_setLeftCustomView:nil];
    [self hx_configureButton:self.leftButton title:title image:nil target:target action:action];
    return self.leftButton;
}

- (UIButton *)hx_setRightTitle:(NSString *)title target:(id)target action:(SEL)action {
    [self hx_setRightCustomView:nil];
    [self hx_configureButton:self.rightButton title:title image:nil target:target action:action];
    return self.rightButton;
}

- (UIButton *)hx_setLeftImage:(UIImage *)image target:(id)target action:(SEL)action {
    [self hx_setLeftCustomView:nil];
    [self hx_configureButton:self.leftButton title:nil image:image target:target action:action];
    return self.leftButton;
}

- (UIButton *)hx_setRightImage:(UIImage *)image target:(id)target action:(SEL)action {
    [self hx_setRightCustomView:nil];
    [self hx_configureButton:self.rightButton title:nil image:image target:target action:action];
    return self.rightButton;
}

- (void)hx_setLeftCustomView:(UIView *)view {
    if (self.leftCustomView != view) {
        [self.leftCustomView removeFromSuperview];
        self.leftCustomView = view;
        if (view) {
            [self.contentView addSubview:view];
        }
    }
    self.leftButton.hidden = view != nil || (self.leftButton.currentTitle.length == 0 && self.leftButton.currentImage == nil);
    [self setNeedsLayout];
}

- (void)hx_setRightCustomView:(UIView *)view {
    if (self.rightCustomView != view) {
        [self.rightCustomView removeFromSuperview];
        self.rightCustomView = view;
        if (view) {
            [self.contentView addSubview:view];
        }
    }
    self.rightButton.hidden = view != nil || (self.rightButton.currentTitle.length == 0 && self.rightButton.currentImage == nil);
    [self setNeedsLayout];
}

- (void)hx_updateAppearanceWithConfiguration:(HXPhotoConfiguration *)configuration
                                  titleColor:(UIColor *)titleColor
                                   tintColor:(UIColor *)tintColor
                             backgroundColor:(UIColor *)backgroundColor {
    self.tintColor = tintColor;
    self.titleLabel.textColor = titleColor ?: tintColor;
    self.barStyle = configuration.navBarStyle;
    self.translucent = configuration.navBarTranslucent;
    self.barTintColor = backgroundColor;
    self.backgroundImage = configuration.navBarBackgroundImage;
    self.transparentBackground = NO;
}

- (void)hx_configureButton:(UIButton *)button title:(NSString *)title image:(UIImage *)image target:(id)target action:(SEL)action {
    button.hidden = title.length == 0 && image == nil;
    [button setTitle:title forState:UIControlStateNormal];
    [button setImage:image forState:UIControlStateNormal];
    [button removeTarget:nil action:NULL forControlEvents:UIControlEventAllEvents];
    if (target && action) {
        [button addTarget:target action:action forControlEvents:UIControlEventTouchUpInside];
    }
    [self setNeedsLayout];
}

- (void)hx_refreshBackground {
    if (self.transparentBackground) {
        self.effectView.hidden = YES;
        self.backgroundImageView.hidden = YES;
        self.colorView.hidden = YES;
        self.backgroundColor = UIColor.clearColor;
        return;
    }
    BOOL showImage = self.backgroundImage != nil;
    self.backgroundImageView.hidden = !showImage;
    if (showImage) {
        self.effectView.hidden = YES;
        self.colorView.hidden = YES;
        self.backgroundColor = UIColor.clearColor;
        return;
    }
    UIColor *color = self.barTintColor;
    if (self.translucent && !color) {
        self.effectView.hidden = NO;
        UIBlurEffectStyle style = self.barStyle == UIBarStyleBlack ? UIBlurEffectStyleSystemChromeMaterialDark : UIBlurEffectStyleSystemChromeMaterial;
        self.effectView.effect = [UIBlurEffect effectWithStyle:style];
        self.colorView.hidden = YES;
        self.backgroundColor = UIColor.clearColor;
        return;
    }
    self.effectView.hidden = YES;
    self.colorView.hidden = NO;
    self.colorView.backgroundColor = color ?: [UIColor systemBackgroundColor];
    self.backgroundColor = self.colorView.backgroundColor;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.effectView.frame = self.bounds;
    self.backgroundImageView.frame = self.bounds;
    self.colorView.frame = self.bounds;
    CGFloat statusHeight = 0;
    if (self.hx_h > HXStatusBarHeight + 20) {
        statusHeight = HXStatusBarHeight;
    }
    self.contentView.frame = CGRectMake(0, statusHeight, self.hx_w, MAX(self.hx_h - statusHeight, 0));
    CGFloat contentHeight = self.contentView.hx_h;
    CGFloat side = 12;
    UIView *leftView = (self.leftCustomView && !self.leftCustomView.hidden) ? self.leftCustomView : (self.leftButton.hidden ? nil : self.leftButton);
    UIView *rightView = (self.rightCustomView && !self.rightCustomView.hidden) ? self.rightCustomView : (self.rightButton.hidden ? nil : self.rightButton);
    if (leftView == self.leftButton) {
        [self.leftButton sizeToFit];
        self.leftButton.hx_h = contentHeight;
        self.leftButton.hx_w = MAX(self.leftButton.hx_w + 8, 44);
    }
    if (rightView == self.rightButton) {
        [self.rightButton sizeToFit];
        self.rightButton.hx_h = contentHeight;
        self.rightButton.hx_w = MAX(self.rightButton.hx_w + 8, 44);
    }
    if (leftView) {
        leftView.hx_x = side;
        leftView.hx_centerY = contentHeight / 2.0;
    }
    if (rightView) {
        rightView.hx_x = self.contentView.hx_w - side - rightView.hx_w;
        rightView.hx_centerY = contentHeight / 2.0;
    }
    CGFloat leftLimit = leftView ? CGRectGetMaxX(leftView.frame) + 8 : side;
    CGFloat rightLimit = rightView ? rightView.hx_x - 8 : self.contentView.hx_w - side;
    if (self.titleView) {
        if (self.titleView.hx_w < 1 || self.titleView.hx_h < 1) {
            self.titleView.hx_size = CGSizeMake(MAX(rightLimit - leftLimit, 0), contentHeight);
        }
        self.titleView.hx_centerY = contentHeight / 2.0;
        self.titleView.hx_centerX = self.contentView.hx_w / 2.0;
        if (CGRectGetMinX(self.titleView.frame) < leftLimit) {
            self.titleView.hx_x = leftLimit;
        }
        if (CGRectGetMaxX(self.titleView.frame) > rightLimit) {
            self.titleView.hx_w = MAX(rightLimit - self.titleView.hx_x, 0);
        }
    } else {
        self.titleLabel.frame = CGRectMake(leftLimit, 0, MAX(rightLimit - leftLimit, 0), contentHeight);
    }
}

- (UIVisualEffectView *)effectView {
    if (!_effectView) {
        _effectView = [[UIVisualEffectView alloc] init];
        _effectView.userInteractionEnabled = NO;
    }
    return _effectView;
}

- (UIImageView *)backgroundImageView {
    if (!_backgroundImageView) {
        _backgroundImageView = [[UIImageView alloc] init];
        _backgroundImageView.userInteractionEnabled = NO;
        _backgroundImageView.contentMode = UIViewContentModeScaleAspectFill;
        _backgroundImageView.clipsToBounds = YES;
    }
    return _backgroundImageView;
}

- (UIView *)colorView {
    if (!_colorView) {
        _colorView = [[UIView alloc] init];
        _colorView.userInteractionEnabled = NO;
    }
    return _colorView;
}

- (UIView *)contentView {
    if (!_contentView) {
        _contentView = [[UIView alloc] init];
    }
    return _contentView;
}

- (UILabel *)titleLabel {
    if (!_titleLabel) {
        _titleLabel = [[UILabel alloc] init];
        _titleLabel.textAlignment = NSTextAlignmentCenter;
        _titleLabel.font = [UIFont boldSystemFontOfSize:17];
        _titleLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    }
    return _titleLabel;
}

- (UIButton *)leftButton {
    if (!_leftButton) {
        _leftButton = [UIButton buttonWithType:UIButtonTypeSystem];
        _leftButton.hidden = YES;
        _leftButton.titleLabel.font = [UIFont systemFontOfSize:17];
        _leftButton.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
    }
    return _leftButton;
}

- (UIButton *)rightButton {
    if (!_rightButton) {
        _rightButton = [UIButton buttonWithType:UIButtonTypeSystem];
        _rightButton.hidden = YES;
        _rightButton.titleLabel.font = [UIFont systemFontOfSize:17];
        _rightButton.contentHorizontalAlignment = UIControlContentHorizontalAlignmentRight;
    }
    return _rightButton;
}

@end

@implementation UIViewController (HXPhotoCustomNavigationBar)

- (void)setHx_navigationBar:(HXPhotoCustomNavigationBar *)hx_navigationBar {
    objc_setAssociatedObject(self, @selector(hx_navigationBar), hx_navigationBar, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (HXPhotoCustomNavigationBar *)hx_navigationBar {
    return objc_getAssociatedObject(self, @selector(hx_navigationBar));
}

@end

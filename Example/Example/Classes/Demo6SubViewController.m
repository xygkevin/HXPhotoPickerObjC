//
//  Demo6SubViewController.m
//  HXPhotoPickerExample
//
//  Created by Silence on 2017/7/26.
//  Copyright © 2017年 Silence. All rights reserved.
//

#import "Demo6SubViewController.h"
#import "HXPhotoView.h"

static const CGFloat kPhotoViewMargin = 12.0;

@interface Demo6SubViewController ()<HXPhotoViewDelegate>

@property (strong, nonatomic) UIScrollView *scrollView;

@end

@implementation Demo6SubViewController
- (void)hx_updateColorAppearance {
    [self preferredStatusBarUpdateAnimation];
    [self changeStatus];
}
- (UIStatusBarStyle)preferredStatusBarStyle {
    if (UITraitCollection.currentTraitCollection.userInterfaceStyle == UIUserInterfaceStyleDark) {
        return UIStatusBarStyleLightContent;
    }
    return UIStatusBarStyleDefault;
}
- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self changeStatus];
}

- (void)changeStatus {
    [self setNeedsStatusBarAppearanceUpdate];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    HXRegisterColorAppearanceChanges(self, @selector(hx_updateColorAppearance));

    // Fallback on earlier versions
    self.view.backgroundColor = [UIColor whiteColor];
    self.view.backgroundColor = [UIColor colorWithDynamicProvider:^UIColor * _Nonnull(UITraitCollection * _Nonnull traitCollection) {
        if (traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark) {
            return UIColor.blackColor;
        }
        return UIColor.whiteColor;
    }];
    
    
    UIScrollView *scrollView = [[UIScrollView alloc] initWithFrame:self.view.bounds];
    scrollView.alwaysBounceVertical = YES;
    scrollView.contentSize = CGSizeMake(self.view.bounds.size.width, 0);
    [self.view addSubview:scrollView];
    self.scrollView = scrollView;
    
    CGFloat width = scrollView.frame.size.width;
    self.manager.configuration.photoEditConfigur.onlyCliping = NO;
    self.manager.configuration.photoEditConfigur.aspectRatio = HXPhotoEditAspectRatioType_None;
    self.manager.configuration.photoEditConfigur.isRoundCliping = NO;
    HXPhotoView *photoView = [[HXPhotoView alloc] initWithFrame:CGRectMake(kPhotoViewMargin, kPhotoViewMargin, width - kPhotoViewMargin * 2, 0) manager:self.manager];
    photoView.delegate = self;
    photoView.outerCamera = YES;
    photoView.previewShowDeleteButton = YES;
    [scrollView addSubview:photoView];
}
- (void)dealloc { 
    [self.manager clearSelectedList];
}

#pragma mark - HXPhotoViewDelegate
- (void)photoView:(HXPhotoView *)photoView changeComplete:(NSArray<HXPhotoModel *> *)allList photos:(NSArray<HXPhotoModel *> *)photos videos:(NSArray<HXPhotoModel *> *)videos original:(BOOL)isOriginal {
    NSSLog(@"%@",allList);
}
- (void)photoView:(HXPhotoView *)photoView updateFrame:(CGRect)frame
{
    self.scrollView.contentSize = CGSizeMake(self.scrollView.frame.size.width, CGRectGetMaxY(frame) + kPhotoViewMargin);
}

@end

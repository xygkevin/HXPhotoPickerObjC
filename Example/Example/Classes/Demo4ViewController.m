//
//  Demo4ViewController.m
//  HXPhotoPickerExample
//
//  Created by Silence on 2017/7/1.
//  Copyright © 2017年 Silence. All rights reserved.
//

#import "Demo4ViewController.h"
#import "HXPhotoPicker.h"
#import "HXPreviewVideoView.h"
#import <Masonry/Masonry.h>

@interface Demo4ViewController ()<HXAlbumListViewControllerDelegate, HXPhotoViewControllerDelegate>
@property (strong, nonatomic) UIImageView *imageView;
@property (nonatomic, strong) UIButton *selectedButton;
@property (strong, nonatomic) HXPhotoManager *manager;
@property (strong, nonatomic) HXPreviewVideoView *videoView;
@property (strong, nonatomic) HXPhotoEdit *photoEdit;
@end

@implementation Demo4ViewController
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
- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self.videoView cancelPlayer];
}

- (void)changeStatus {
    [self setNeedsStatusBarAppearanceUpdate];
}

- (HXPhotoManager *)manager {
    if (!_manager) {
        _manager = [[HXPhotoManager alloc] initWithType:HXPhotoManagerSelectedTypePhotoAndVideo];
        _manager.configuration.type = HXConfigurationTypeWXChat;
        _manager.configuration.singleSelected = YES;
        _manager.configuration.lookGifPhoto = NO;
        _manager.configuration.albumListTableView = ^(UITableView *tableView) {
//            NSSLog(@"%@",tableView);
        };
        _manager.configuration.videoMaximumSelectDuration = 15.f;
        _manager.configuration.selectVideoBeyondTheLimitTimeAutoEdit = YES;
        _manager.configuration.singleJumpEdit = YES;
//        _manager.configuration.movableCropBox = YES;
        _manager.configuration.photoEditConfigur.onlyCliping = YES;
//        _manager.configuration.photoEditConfigur.aspectRatio = HXPhotoEditAspectRatioType_Custom;
//        _manager.configuration.photoEditConfigur.customAspectRatio = CGSizeMake(1, 1);
        
//        _manager.configuration.movableCropBoxEditSize = YES;
//        _manager.configuration.requestImageAfterFinishingSelection = NO;
//        _manager.configuration.albumShowMode = HXPhotoAlbumShowModePopup;
//        _manager.configuration.movableCropBoxCustomRatio = CGPointMake(16, 9);
    }
    return _manager;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    HXRegisterColorAppearanceChanges(self, @selector(hx_updateColorAppearance));
    // Do any additional setup after loading the view from its nib.
    // Fallback on earlier versions
    self.view.backgroundColor = [UIColor colorWithDynamicProvider:^UIColor * _Nonnull(UITraitCollection * _Nonnull traitCollection) {
        if (traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark) {
            return UIColor.blackColor;
        }
        return UIColor.whiteColor;
    }];
    
    UIBarButtonItem *photo = [[UIBarButtonItem alloc] initWithTitle:@"编辑照片" style:UIBarButtonItemStylePlain target:self action:@selector(editPhoto)];
    
    UIBarButtonItem *video = [[UIBarButtonItem alloc] initWithTitle:@"编辑视频" style:UIBarButtonItemStylePlain target:self action:@selector(editVideo)];
    
    self.navigationItem.rightBarButtonItems = @[photo, video];
    
    self.selectedButton = [UIButton buttonWithType:UIButtonTypeCustom];
    self.selectedButton.titleLabel.font = [UIFont systemFontOfSize:17];
    [self.selectedButton setTitleColor:[UIColor systemBlueColor] forState:UIControlStateNormal];
    [self.selectedButton setTitle:@"去选择" forState:UIControlStateNormal];
    [self.selectedButton addTarget:self action:@selector(selectedPhoto:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.selectedButton];
    [self.selectedButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.mas_equalTo(self.view);
        make.top.mas_equalTo(160);
    }];
    
    self.imageView = [[UIImageView alloc] init];
    self.imageView.contentMode = UIViewContentModeScaleAspectFit;
    self.imageView.backgroundColor = [UIColor lightGrayColor];
    self.imageView.hidden = YES;
    [self.view addSubview:self.imageView];
    [self.imageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.mas_equalTo(self.view);
        make.width.mas_equalTo(300);
        make.height.mas_equalTo(300);
        make.top.mas_equalTo(self.selectedButton.mas_bottom).offset(20);
    }];
    
    self.videoView = [[HXPreviewVideoView alloc] init];
    self.videoView.hidden = YES;
    [self.view addSubview:self.videoView];
    [self.videoView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(self.selectedButton.mas_bottom).offset(20);
        make.centerX.mas_equalTo(self.view);
        make.left.right.mas_equalTo(0);
        make.height.mas_equalTo(300);
    }];
}

- (void)editPhoto {
    HXPhotoModel *photoModel = [HXPhotoModel photoModelWithImage:[UIImage imageNamed:@"wx_head_icon"]];
    photoModel.photoEdit = self.photoEdit;
    HXWeakSelf
    if (self.manager.configuration.useWxPhotoEdit) {
        [self hx_presentWxPhotoEditViewControllerWithConfiguration:self.manager.configuration.photoEditConfigur photoModel:photoModel delegate:nil finish:^(HXPhotoEdit * _Nonnull photoEdit, HXPhotoModel * _Nonnull photoModel, HX_PhotoEditViewController * _Nonnull viewController) {
            if (photoEdit) {
                // 有编辑过
                weakSelf.imageView.image = photoEdit.editPreviewImage;
            }else {
                // 为空则未进行编辑
                weakSelf.imageView.image = photoModel.thumbPhoto;
            }
            // 记录下当前编辑的记录，再次编辑可在上一次基础上进行编辑
            weakSelf.photoEdit = photoEdit;
            NSSLog(@"%@", photoModel);
        } cancel:^(HX_PhotoEditViewController * _Nonnull viewController) {
            NSSLog(@"取消：%@", viewController);
        }];
        
    }else {
        [self hx_presentPhotoEditViewControllerWithManager:self.manager photoModel:photoModel delegate:nil done:^(HXPhotoModel *beforeModel, HXPhotoModel *afterModel, HXPhotoEditViewController *viewController) {
            weakSelf.imageView.image = afterModel.thumbPhoto;
            NSSLog(@"%@", afterModel);
        } cancel:^(HXPhotoEditViewController *viewController) {
            NSSLog(@"取消：%@", viewController);
        }];
    }
}

- (void)editVideo {
    
    NSURL *url = [[NSBundle mainBundle] URLForResource:@"c81" withExtension:@"mp4"];
    HXPhotoModel *videoModel = [HXPhotoModel photoModelWithVideoURL:url];
    
    HXWeakSelf
    [self hx_presentVideoEditViewControllerWithManager:self.manager videoModel:videoModel delegate:nil done:^(HXPhotoModel *beforeModel, HXPhotoModel *afterModel, HXVideoEditViewController *viewController) {
        // 编辑之前的视频地址  beforeModel.videoURL
        // 编辑之后的视频地址  afterModel.videoURL
        weakSelf.imageView.image = afterModel.thumbPhoto;
        NSSLog(@"%@", afterModel);
    } cancel:^(HXVideoEditViewController *viewController) {
        NSSLog(@"%@", viewController);
    }];
    
}
- (void)selectedPhoto:(UIButton *)sender {
    self.manager.configuration.saveSystemAblum = YES;
    HXWeakSelf
    [self hx_presentSelectPhotoControllerWithManager:self.manager didDone:^(NSArray<HXPhotoModel *> *allList, NSArray<HXPhotoModel *> *photoList, NSArray<HXPhotoModel *> *videoList, BOOL isOriginal, UIViewController *viewController, HXPhotoManager *manager) {
        HXPhotoModel *model = allList.firstObject;
        
        if (model.subType == HXPhotoModelMediaSubTypePhoto) {
            self.imageView.hidden = NO;
            self.videoView.hidden = YES;
            [weakSelf.view hx_showLoadingHUDText:@"获取图片中"];
            [model requestPreviewImageWithSize:PHImageManagerMaximumSize startRequestICloud:nil progressHandler:nil success:^(UIImage *image, HXPhotoModel *model, NSDictionary *info) {
                [weakSelf.view hx_handleLoading];
                weakSelf.imageView.image = image;
                weakSelf.photoEdit = nil;
            } failed:^(NSDictionary *info, HXPhotoModel *model) {
                [weakSelf.view hx_handleLoading];
                [weakSelf.view hx_showImageHUDText:@"获取失败"];
            }];
        }else  if (model.subType == HXPhotoModelMediaSubTypeVideo) {
            self.imageView.hidden = YES;
            self.videoView.hidden = NO;
            [weakSelf.videoView cancelPlayer];
            weakSelf.videoView.model = model;
            NSSLog(@"%ld个视频",videoList.count);
        }
    } cancel:^(UIViewController *viewController, HXPhotoManager *manager) {
        NSSLog(@"取消了");
    }];
}
- (void)albumListViewController:(HXAlbumListViewController *)albumListViewController didDoneAllList:(NSArray<HXPhotoModel *> *)allList photos:(NSArray<HXPhotoModel *> *)photoList videos:(NSArray<HXPhotoModel *> *)videoList original:(BOOL)original {
    if (photoList.count > 0) {
        HXPhotoModel *model = photoList.firstObject;
        self.imageView.image = model.previewPhoto;
        self.photoEdit = nil;
        NSSLog(@"%ld张图片",photoList.count);
    }else if (videoList.count > 0) {
        
    }
}
- (void)photoViewController:(HXPhotoViewController *)photoViewController didDoneAllList:(NSArray<HXPhotoModel *> *)allList photos:(NSArray<HXPhotoModel *> *)photoList videos:(NSArray<HXPhotoModel *> *)videoList original:(BOOL)original {
    if (photoList.count > 0) {
        HXPhotoModel *model = photoList.firstObject;
        self.imageView.image = model.previewPhoto;
        self.photoEdit = nil;
        NSSLog(@"%ld张图片",photoList.count);
    }else if (videoList.count > 0) {
        
    }
}
@end

#import "BoardView.h"
#include "2048.h"

#define COLOR_BACKGROUND 0xFFFAF8EF

static UIColor *ColorFromARGB(unsigned int argb) {
	CGFloat a = ((argb >> 24) & 0xFF) / 255.0f;
	CGFloat r = ((argb >> 16) & 0xFF) / 255.0f;
	CGFloat g = ((argb >> 8)  & 0xFF) / 255.0f;
	CGFloat b = (argb         & 0xFF) / 255.0f;
	return [UIColor colorWithRed:r green:g blue:b alpha:a];
}

/* Pure CoreGraphics rounded rect path compatible with iOS 3.0+ (no UIBezierPath iOS 3.2+ dependency) */
static void FillRoundedRect(CGContextRef ctx, CGRect rect, CGFloat radius) {
	CGFloat minX = CGRectGetMinX(rect);
	CGFloat midX = CGRectGetMidX(rect);
	CGFloat maxX = CGRectGetMaxX(rect);
	CGFloat minY = CGRectGetMinY(rect);
	CGFloat midY = CGRectGetMidY(rect);
	CGFloat maxY = CGRectGetMaxY(rect);

	CGContextBeginPath(ctx);
	CGContextMoveToPoint(ctx, minX, midY);
	CGContextAddArcToPoint(ctx, minX, minY, midX, minY, radius);
	CGContextAddArcToPoint(ctx, maxX, minY, maxX, midY, radius);
	CGContextAddArcToPoint(ctx, maxX, maxY, midX, maxY, radius);
	CGContextAddArcToPoint(ctx, minX, maxY, minX, midY, radius);
	CGContextClosePath(ctx);
	CGContextFillPath(ctx);
}

@implementation BoardView

@synthesize bestScore = _bestScore;

- (id)initWithFrame:(CGRect)frame {
	self = [super initWithFrame:frame];
	if (self) {
		self.backgroundColor = ColorFromARGB(COLOR_BACKGROUND);
		self.contentMode = UIViewContentModeRedraw;
		self.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
	}
	return self;
}

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

- (void)drawScoreBox:(CGRect)rect title:(NSString *)title value:(NSInteger)value context:(CGContextRef)ctx {
	[ColorFromARGB(COLOR_BOARD) setFill];
	FillRoundedRect(ctx, rect, 5.0f);

	CGRect highlightRect = CGRectInset(rect, 1.0f, 1.0f);
	highlightRect.size.height = rect.size.height * 0.45f;
	[[UIColor colorWithWhite:1.0f alpha:0.12f] setFill];
	FillRoundedRect(ctx, highlightRect, 4.0f);

	UIFont *labelFont = [UIFont fontWithName:@"HelveticaNeue-Bold" size:10.0f];
	UIFont *valueFont = [UIFont fontWithName:@"HelveticaNeue-Bold" size:19.0f];

	[[UIColor colorWithRed:0.93f green:0.89f blue:0.85f alpha:1.0f] setFill];
	CGRect titleRect = CGRectMake(rect.origin.x, rect.origin.y + 5.0f, rect.size.width, 13.0f);
	[title drawInRect:titleRect
			 withFont:labelFont
		lineBreakMode:UILineBreakModeClip
			alignment:UITextAlignmentCenter];

	[[UIColor whiteColor] setFill];
	CGRect valRect = CGRectMake(rect.origin.x, rect.origin.y + 18.0f, rect.size.width, 24.0f);
	[[NSString stringWithFormat:@"%ld", (long)value] drawInRect:valRect
													   withFont:valueFont
												  lineBreakMode:UILineBreakModeClip
													  alignment:UITextAlignmentCenter];
}

- (void)drawRect:(CGRect)rect {
	CGContextRef ctx = UIGraphicsGetCurrentContext();
	if (!ctx) {
		return;
	}

	CGFloat width = CGRectGetWidth(rect);
	CGFloat height = CGRectGetHeight(rect);

	[ColorFromARGB(COLOR_BACKGROUND) setFill];
	CGContextFillRect(ctx, rect);

	CGFloat sideMargin = 14.0f;
	CGFloat boardSize = MIN(width - sideMargin * 2.0f, height - 110.0f);
	if (boardSize < 200.0f) {
		boardSize = width - 20.0f;
	}
	CGFloat boardX = floorf((width - boardSize) * 0.5f);
	CGFloat headerY = 14.0f;

	UIFont *heroFont = [UIFont fontWithName:@"HelveticaNeue-Bold" size:38.0f];
	[ColorFromARGB(COLOR_TEXT) setFill];
	[@"2048" drawInRect:CGRectMake(boardX, headerY, 120.0f, 44.0f)
			   withFont:heroFont
		  lineBreakMode:UILineBreakModeClip
			  alignment:UITextAlignmentLeft];

	UIFont *subFont = [UIFont fontWithName:@"HelveticaNeue" size:11.0f];
	[[UIColor colorWithRed:0.56f green:0.52f blue:0.48f alpha:1.0f] setFill];
	[@"Swipe tiles to reach 2048" drawInRect:CGRectMake(boardX, headerY + 42.0f, 160.0f, 16.0f)
									withFont:subFont
							   lineBreakMode:UILineBreakModeClip
								   alignment:UITextAlignmentLeft];

	CGFloat boxW = 74.0f;
	CGFloat boxH = 46.0f;
	CGFloat bestX = boardX + boardSize - boxW;
	CGFloat scoreX = bestX - boxW - 8.0f;

	[self drawScoreBox:CGRectMake(scoreX, headerY + 2.0f, boxW, boxH)
				 title:@"SCORE"
				 value:(NSInteger)e_score
			   context:ctx];

	[self drawScoreBox:CGRectMake(bestX, headerY + 2.0f, boxW, boxH)
				 title:@"BEST"
				 value:self.bestScore
			   context:ctx];

	CGFloat boardY = headerY + 68.0f;
	if (height > 460.0f) {
		boardY += floorf((height - boardY - boardSize - 32.0f) * 0.35f);
	}
	CGRect boardRect = CGRectMake(boardX, boardY, boardSize, boardSize);
	[ColorFromARGB(COLOR_BOARD) setFill];
	FillRoundedRect(ctx, boardRect, 8.0f);

	CGFloat gap = 10.0f;
	CGFloat tileSize = floorf((boardSize - gap * (LINE_SIZE + 1)) / (CGFloat)LINE_SIZE);

	for (int r = 0; r < LINE_SIZE; ++r) {
		for (int c = 0; c < LINE_SIZE; ++c) {
			int value = e_board[r * LINE_SIZE + c];
			unsigned int bgARGB = e_background(value);
			unsigned int fgARGB = e_foreground(value);

			CGFloat tx = boardX + gap + c * (tileSize + gap);
			CGFloat ty = boardY + gap + r * (tileSize + gap);
			CGRect tileRect = CGRectMake(tx, ty, tileSize, tileSize);

			[ColorFromARGB(bgARGB) setFill];
			FillRoundedRect(ctx, tileRect, 4.0f);

			if (value > 0) {
				CGRect topLip = CGRectMake(tx + 1.0f, ty + 1.0f, tileSize - 2.0f, 2.0f);
				[[UIColor colorWithWhite:1.0f alpha:0.28f] setFill];
				CGContextFillRect(ctx, topLip);

				NSString *numStr = [NSString stringWithFormat:@"%d", value];
				CGFloat fontSize = 28.0f;
				if (value >= 1000) {
					fontSize = 21.0f;
				} else if (value >= 100) {
					fontSize = 24.0f;
				}

				UIFont *numFont = [UIFont fontWithName:@"HelveticaNeue-Bold" size:fontSize];
				[ColorFromARGB(fgARGB) setFill];

				CGSize textSize = [numStr sizeWithFont:numFont];
				CGRect textRect = CGRectMake(
					tx,
					ty + floorf((tileSize - textSize.height) * 0.5f),
					tileSize,
					textSize.height
				);
				[numStr drawInRect:textRect
						  withFont:numFont
					 lineBreakMode:UILineBreakModeClip
						 alignment:UITextAlignmentCenter];
			}
		}
	}

	UIFont *footerFont = [UIFont fontWithName:@"HelveticaNeue" size:10.5f];
	[[UIColor colorWithRed:0.60f green:0.56f blue:0.52f alpha:1.0f] setFill];
	[@"EXL/2048 · iOS 3.0-6.1 Theos Port" drawInRect:CGRectMake(boardX, boardY + boardSize + 12.0f, boardSize, 16.0f)
											   withFont:footerFont
										  lineBreakMode:UILineBreakModeClip
											  alignment:UITextAlignmentCenter];
}

#pragma clang diagnostic pop

@end

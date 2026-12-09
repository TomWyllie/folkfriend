<template>
    <transition name="fade">
        <div 
            v-show="visible"
            class="fullscreen-score-wrapper" 
            @click="close"
            ref="scoreWrapper"
        >
            <div>
                <div class="abc-js-placeholder" ref="abcScore"></div>
            </div>
        </div>
    </transition>
</template>

<script>
    import eventBus from '@/eventBus.js';
    import ABCJS from 'abcjs';

    export default {
        name: 'FullscreenScore',
        data: function () {
            return {
                visible: false,
                svgVbWidth: null,
                svgVbHeight: null,
            };
        },
        computed: {},
        methods: {
            close: function() {
                // Necessary to avoid (closing by clicking) leaving an erroneous
                //  entry on the history stack.
                if(window.history.state.fullscreenScore === true) {
                    window.history.back();
                }
                // This function part is idempotent
                document.documentElement.classList.remove('no-scroll');
                this.visible = false;
            },
            renderScore: function(abcText) {
                
                this.$nextTick(() => {
                    const scoreElement = this.$refs.abcScore;
                    ABCJS.renderAbc(scoreElement, abcText, {responsive: 'resize'});
                    
                    let svgViewbox = scoreElement.firstChild.viewBox;
                    this.svgVbWidth = svgViewbox.baseVal.width;
                    this.svgVbHeight = svgViewbox.baseVal.height;
                    this.resize();
                });
            },
            getWrapperDimensions: function() {
                // This is not very nice

                const wrapperElem = this.$refs.scoreWrapper;

                const style = getComputedStyle(wrapperElem);
                const padX = parseFloat(style.paddingLeft) + parseFloat(style.paddingRight);
                const padY = parseFloat(style.paddingTop) + parseFloat(style.paddingBottom);

                let wrapperWidth = wrapperElem.clientWidth - padX;
                let wrapperHeight = wrapperElem.clientHeight - padY;

                return {
                    width: wrapperWidth, 
                    height: wrapperHeight
                };

            },
            setScoreDimensions: function(width, height) {
                let scoreContainer = this.$refs.scoreWrapper.firstChild;
                scoreContainer.style = `width: ${width}px; height: ${height}px;`

            },
            resize: function() {
                if(!this.svgVbWidth || !this.svgVbHeight) {
                    return;
                }

                // Calculate sizing based on SVG's own size. Too much of a faff
                //  to do this with pure CSS. Sizing should satisfy the 
                //  following:
                //  1) Score fills width of screen, where possible
                //  2) If (1) causes height to overflow, reduce the width
                //  3) Cap the minimum width in (2), overflowing vertically as
                //      as last resort for long tunes.
                const minWidthFraction = 0.6;
                const overflowedWidthFraction = 0.8;

                let wrapperDims = this.getWrapperDimensions();

                let svgRatio = this.svgVbWidth / this.svgVbHeight;
                let wrapperRatio = wrapperDims.width / wrapperDims.height;

                if (svgRatio >= wrapperRatio) {
                    // Case (1) => then width is the constraint
                    let scoreWidth = wrapperDims.width; 
                    let scoreHeight = scoreWidth / svgRatio; 
                    this.setScoreDimensions(scoreWidth, scoreHeight);
                    return;
                }

                // Otherwise, assume case (2); that height is the constraint.
                //  Devise the width satisfying the SVG aspect ratio.
                var scoreHeight = wrapperDims.height;
                var scoreWidth = scoreHeight * svgRatio;

                // Now verify that this has not violated constraint (3).
                let minScoreWidth = wrapperDims.width * minWidthFraction;
                if(scoreWidth < minScoreWidth) {
                    // Height constraint violated, an overflow is now 
                    //  unavoidable. Expand the width to be a bit larger
                    //  because it's probably now a pain to have it only
                    //  filling a narrow part of the screen.
                    scoreWidth = overflowedWidthFraction * wrapperDims.width;
                    scoreHeight = scoreWidth / svgRatio; 
                }
                
                this.setScoreDimensions(scoreWidth, scoreHeight);
                return;
            }
        },
        beforeDestroy: function() {
            window.removeEventListener('resize', this.resize);

            // This shouldn't be necessary but not a bad extra precaution
            document.documentElement.classList.remove('no-scroll');
        },
        mounted: function() {
            eventBus.$on('loadFullscreenScore', event => {
                this.visible = true;
                this.renderScore(event.abcText);
                document.documentElement.classList.add('no-scroll');

                // Need to track with history API
                let handler = () => {
                    this.close();
                    // This function unregisters itself
                    window.removeEventListener("popstate", handler);
                }
                
                window.history.pushState({ fullscreenScore: true }, '');
                window.addEventListener("popstate", handler);
            });

            window.addEventListener('resize', this.resize, { passive: true });
        }
    };
</script>

<style>

    .fullscreen-score-wrapper {
        position: fixed;
        top: 0;
        left: 0;
        width: 100vw;
        height: 100vh;
        z-index: 100;

        padding: 0.5em;
        background-color: white;

        /* Centering for underfull grid, but bias slightly to top */
        display: grid;
        justify-content: center;
        grid-template-rows: 1fr 2fr 2fr;
        overflow-y: auto;

        &>div {
            grid-row: 2;
        }
    }


    .fade-enter-active,
    .fade-leave-active {
        transition: opacity 100ms ease;
    }

    .fade-enter,
    .fade-leave-to {
        opacity: 0;
    }

</style>